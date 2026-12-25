/*
    Copyright Nam_exx00 All Rights Reserved

    Licensed under the Apache License, Version 2.0 (the "License");
    you may not use this file except in compliance with the License.
    You may obtain a copy of the License at

        http://www.apache.org/licenses/LICENSE-2.0

    Unless required by applicable law or agreed to in writing, software
    distributed under the License is distributed on an "AS IS" BASIS,
    WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
    See the License for the specific language governing permissions and
    limitations under the License.
*/

module parser;

import itm;
import escap;
import std.conv;
import std.string;

enum Mode {kw, expr, text, num, ch, cmt}

Item[] parse(string text) {
    Item[] result;

    enum Chmod {Adding, Escape, Finished}

    Item item;
    string buf;
    ulong depth;
    ulong val;
    Type type;
    Mode mode;
    Chmod chmod;
    

    foreach (ch; text) final switch (mode) {
        case Mode.kw: switch (ch) {
            item.type = type;
            case ' ': case '\n':
                if (buf.length) {
                    final switch (type) {
                        case Type.kw: item.text = buf.strip; break;
                        case Type.text: item.text = buf; break;
                        case Type.expr: item.arr = parse(buf); break;
                        case Type.num: item.val = buf.to!long; break;
                    }
                    item.type = type;
                    result ~= item;
                    buf = null;
                    type = Type.kw;
                }
                break;
            case '`': mode = Mode.cmt; break;
            case '\'': type = Type.num; mode = Mode.ch; break;
            case '(': type = Type.expr; mode = Mode.expr; break;
            case '"': type = Type.text; mode = Mode.text; break;
            case ')':
                if (buf.length) {
                    final switch (type) {
                        case Type.kw: item.text = buf.strip; break;
                        case Type.text: item.text = buf; break;
                        case Type.expr: item.arr = parse(buf); break;
                        case Type.num: item.val = buf.to!long; break;
                    }
                    item.type = type;
                    result ~= item;
                    buf = null;
                    type = Type.kw;
                }
                goto finished;
                break;
            default: buf ~= ch; if (ch == '0' || ch == '1' || ch == '2' || ch == '3' || ch == '4' || ch == '5' || ch == '6' || ch == '7' || ch == '8' || ch == '9') {
                type = Type.num;
                mode = Mode.num;
            }
        } break;
        case Mode.cmt: if (ch == '`') mode = Mode.kw; break;
        case Mode.ch: final switch (chmod) {
            case Chmod.Adding:
                if (ch == '\'') chmod = Chmod.Escape;
                else {
                    val = ch;
                    chmod = Chmod.Finished;
                }
                break;
            case Chmod.Escape:
                val = escape(ch);
                chmod = Chmod.Finished;
                break;
            case Chmod.Finished: mode = Mode.kw; break;
        } break;
        case Mode.num: if (ch == '0' || ch == '1' || ch == '2' || ch == '3' || ch == '4' || ch == '5' || ch == '6' || ch == '7' || ch == '8' || ch == '9') buf ~= ch;
        else {
            item.type = Type.num;
            item.val = buf.to!long;
            result ~= item;
            buf = null;
            type = Type.kw;
            mode = Mode.kw;
        } break;
        case Mode.expr: if (ch == '(') {
            depth++;
            buf ~= '(';
        } else if (ch == ')') {
            if (depth) {
                buf ~= ')';
                depth--;
            } else {
                item.type = Type.expr;
                item.arr = parse(buf);
                result ~= item;
                buf = null;
                type = Type.kw;
                mode = Mode.kw;
            }
        } else buf ~= ch;
            break;
        case Mode.text:
            if (ch == '"') mode = Mode.kw;
            else buf ~= ch;
            break;
        break;
    }

    if (buf.length) {
        item.type = type;
        final switch (type) {
            case Type.kw: item.text = buf.strip; break;
            case Type.text: item.text = buf; break;
            case Type.expr: item.arr = parse(buf); break;
            case Type.num: item.val = buf.to!long; break;
        }
        result ~= item;
        buf = null;
    }

    finished: return result;
}