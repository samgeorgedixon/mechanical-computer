#include "parse.h"

#include <string>
#include <vector>
#include <fstream>
#include <iostream>

#include "core.h"

std::vector<std::vector<std::string>> ParseASMFile(std::string srcPath) {
    std::vector<std::vector<std::string>> lines;

    std::ifstream srcFile(srcPath);

    if (!srcFile.is_open()) {
        printf("Unable to open src.asm file: %s\n", srcPath.c_str());

        srcFile.close();
        return {};
    }

    std::string line;
    std::string str;
    std::vector<std::string> lineTokens;

    while (getline(srcFile, line)) {
        line = Trim(line);

        if (line.empty()) {
            continue;
        }

        for (int i = 0; i < line.size(); i++) {
            if (line[i] == ' ' || line[i] == ',' || line[i] == '\t' || line[i] == '[' || line[i] == ']') {
                if (str.empty()) {
                    continue;
                }
                lineTokens.push_back(str);
                str = "";
            }
            else if (line[i] == '%' || line[i] == ':') {
                if (!str.empty()) {
                    lineTokens.push_back(str);
                    str = "";
                }
                lineTokens.push_back(std::string() + line[i]);
            }
            else if (line[i] == '/' && line[i + 1] == '/') {
                if (!str.empty()) {
                    lineTokens.push_back(str);
                    str = "";
                }
                if (!lineTokens.empty()) {
                    lines.push_back(lineTokens);
                    lineTokens.clear();
                }
                break;
            }
            else if (line[i] == '"' || line[i] == '\'') {
                if (!str.empty()) {
                    lineTokens.push_back(str);
                    str = "";
                }
                lineTokens.push_back(std::string() + line[i]);
                i++;

                while (((line[i] != '"' && line[i] != '\'') || line[i - 1] == '\\') && i < line.size() - 1) {
                    str.push_back(line[i]);
                    i++;
                }
                lineTokens.push_back(str);
                str = "";

                lineTokens.push_back(std::string() + line[i]);
            }
            else {
                str.push_back(line[i]);
            }
        }

        if (!str.empty()) {
            lineTokens.push_back(str);
            str = "";
        }
        if (!lineTokens.empty()) {
            lines.push_back(lineTokens);
            lineTokens.clear();
        }
    }
    srcFile.close();

    return lines;
}
