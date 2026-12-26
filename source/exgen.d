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

module exgen;

import ops;
import maker;
import itm;
import parser;

import core.exception;

private ubyte[] result;
private Item[Item] macros;

ubyte[] genex(string text, string[string] flags = new string[string]) {
    foreach (key, value; flags) macros[Item(Type.kw, key)] = Item(Type.kw, flags[value]); 
    result = [];
    eval(text.parse);
    return result;
}

private void eval(Item[] expr) {
    foreach (item; expr) {
        auto parts = item.arr.dup;
        macros[Item(Type.kw, "bytes")] = Item(Type.num, val: result.length);
        macros[Item(Type.kw, "macros")] = Item(Type.num, val: macros.length);
        foreach (ref part; parts) part = macros.get(part, part);
        if (parts[0].type == Type.expr) eval(parts[0].arr);
        else {
            auto op = parts[0].text;
            if (op == "def") macros[parts[1]] = parts[2];
            else try result ~= make(cast(ubyte)parts[1].val, immop[op]);
            catch (RangeError) result ~= make(regop[op], 0b11);
        }
    }
}