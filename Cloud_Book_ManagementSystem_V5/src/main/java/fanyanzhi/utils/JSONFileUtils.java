package fanyanzhi.utils;

import org.apache.commons.io.IOUtils;

import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.IOException;

public class JSONFileUtils {
    //从文件中读取JSON字符串
    public static String readFile(String path) {
        try {
            FileInputStream fis = new FileInputStream(path);
            return IOUtils.toString(fis, "utf-8");
        } catch (IOException e) {
            e.printStackTrace();
        }
        return null;
    }
    //将JSON字符串写入文件
    public static void writeFile(String path, String content) {
        try {
            // 修正参数顺序：先路径，后内容
            IOUtils.write(content, new FileOutputStream(path), "utf-8");
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}