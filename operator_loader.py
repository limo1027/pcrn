"""在完整语法分析之前收集源码 import 模块里的自定义运算符。

运算符是全局语法设施：模块里定义 `def (a) @ (b)` 后，导入该模块的文件
可以直接写 `a @ b`。因为解析表达式时需要知道运算符的优先级，这一步必须
发生在 Parser.parse() 之前。
"""

from token_parse import split_token
from ast_parse import Parser
import cpcrn_support


class OperatorDiscoveryError(Exception):
    pass


def scan_imports(tokens):
    """扫描 token 流中的 import / from-import 头。

    返回 [(module, alias, names), ...]；names 为 [(orig, alias), ...]。
    仅用于依赖发现，不校验语句是否位于顶层。
    """
    out = []
    i = 0
    n = len(tokens)
    while i < n:
        tok = tokens[i]
        if tok.type == 'KEYWORD' and tok.value == 'import':
            i += 1
            if i < n and tokens[i].type == 'IDENTIFIER':
                parts = [tokens[i].value]
                i += 1
                while (i + 1 < n and tokens[i].type == 'SYMBOL'
                       and tokens[i].value == '.'
                       and tokens[i + 1].type == 'IDENTIFIER'):
                    parts.append(tokens[i + 1].value)
                    i += 2
                module = '.'.join(parts)
                alias = None
                if i + 1 < n and tokens[i].type == 'KEYWORD' \
                        and tokens[i].value == 'as' \
                        and tokens[i + 1].type == 'IDENTIFIER':
                    alias = tokens[i + 1].value
                    i += 2
                out.append((module, alias, []))
            continue
        if tok.type == 'KEYWORD' and tok.value == 'from':
            i += 1
            if not (i < n and tokens[i].type == 'IDENTIFIER'):
                continue
            parts = [tokens[i].value]
            i += 1
            while (i + 1 < n and tokens[i].type == 'SYMBOL'
                   and tokens[i].value in ('/', '.')
                   and tokens[i + 1].type == 'IDENTIFIER'):
                parts.append(tokens[i].value + tokens[i + 1].value)
                i += 2
            if not (i < n and tokens[i].type == 'KEYWORD'
                    and tokens[i].value == 'import'):
                continue
            i += 1
            names = []
            while i < n and tokens[i].type == 'IDENTIFIER':
                orig = tokens[i].value
                i += 1
                alias = None
                if i + 1 < n and tokens[i].type == 'KEYWORD' \
                        and tokens[i].value == 'as' \
                        and tokens[i + 1].type == 'IDENTIFIER':
                    alias = tokens[i + 1].value
                    i += 2
                names.append((orig, alias))
                if i < n and tokens[i].type == 'SYMBOL' \
                        and tokens[i].value == ',':
                    i += 1
                    continue
                break
            out.append((''.join(parts), None, names))
            continue
        i += 1
    return out


def _merge_operators(target, incoming, origin):
    for op, info in incoming.items():
        old = target.get(op)
        if old is not None:
            if old.get('prio') != info.get('prio') \
                    or old.get('assoc', 'left') \
                    != info.get('assoc', 'left'):
                raise OperatorDiscoveryError(
                    f"Operator '{op}' has conflicting priority/associativity: "
                    f"{old.get('prio')}/{old.get('assoc', 'left')} vs "
                    f"{info.get('prio')}/{info.get('assoc', 'left')}"
                    f" (imported from '{origin}')")
            continue
        target[op] = dict(info)


def _collect(content, source_dir, seen):
    # Parser.__init__ only pre-scans operator headers here; no expressions are parsed.
    own = Parser(split_token(content)).custom_operators
    result = dict(own)
    for module, _alias, _names in scan_imports(split_token(content)):
        scan_list = [(p, True) for p in cpcrn_support.package_parents(module)]
        scan_list.append((module, False))
        for name, is_parent in scan_list:
            try:
                ref = cpcrn_support.find_module(name, source_dir)
            except cpcrn_support.CpcrnError as e:
                raise OperatorDiscoveryError(str(e))
            if ref is None or ref.kind != 'source':
                continue
            if is_parent and not ref.is_package:
                continue
            key = ref.path.resolve()
            if key in seen:
                continue
            seen.add(key)
            try:
                sub_src = ref.path.read_text(encoding='utf-8')
            except OSError as e:
                raise OperatorDiscoveryError(
                    f"cannot read imported module '{ref.path}': {e}")
            sub = _collect(sub_src, source_dir, seen)
            _merge_operators(result, sub, name)
    return result


def collect_imported_operators(content, source_dir=None):
    """返回当前源码可用的全部运算符（自身 + 递归 import 的源码模块）。"""
    return _collect(content, source_dir, set())
