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

import exgen;
import std.file;
import std.stdio;

string app;
size_t len;
string[] files;
string[string] flags;
string[] paths;

string exec(string[] arr) {
    if (!len) return
        "Usage:\n" ~
        "\t" ~ app ~ "                      -> Get Help\n"                  ~
        "\t" ~ app ~ " version              -> Display Version\n"           ~
        "\t" ~ app ~ " (path)               -> Add File\n"                  ~
        "\t" ~ app ~ " (text)               -> Add Text\n"                  ~
        "\t" ~ app ~ " flag   (name) (data) -> Flag with name and data.\n" ~
        "\t" ~ app ~ " result (path)        -> Add Output Path\n"           ~
        "\t" ~ app ~ " build                -> Build To Output Path\n";
    else while (arr.length) {
        if (arr[0] == "version") {
            return
                "Daren Snapshot 20261225-00\n" ~
                "Copyright Nam_exx00\n" ~
                "\n" ~
                "Repository: https://github.com/Nam-exx00/Daren\n";
        } else if (arr[0] == "flag") {
            flags[arr[1]] = arr[2];
            arr = arr[2..$];
        } else if (arr[0] == "result") {
            paths ~= arr[1];
            arr = arr[1..$];
        } else if (arr[0] == "build") {
            string text;
            foreach (file; files) text ~= file ~ "\n";
            auto result = genex(text, flags);
            if (paths.length) foreach (path; paths) std.file.write(path, result);
            else return cast(string)result;
        } else {
            try files ~= readText(arr[0]);
            catch (FileException) files ~= arr[0];
        }
        arr = arr[1..$];
    }

    return null;
}

void main(string[] args) {
    try {
        app = args[0];
        len = args.length - 1;
        std.stdio.write(exec(args[1..$]));
    } catch (Throwable e) {
        std.stdio.stderr.writeln("Daren Assemble Failed: " ~ e.msg);
        debug throw e;
    }
}