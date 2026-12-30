package com.jx.utils;

import lombok.extern.slf4j.Slf4j;

import java.io.IOException;
import java.io.InputStream;
import java.util.Properties;

@Slf4j
public class DotenvLoader {

    public static void loadDotenv() {
        try (InputStream input = DotenvLoader.class.getClassLoader().getResourceAsStream(".env")) {
            if (input == null) {
                log.info(".env file not found in classpath resources, falling back to system environment variables");
                return;
            }

            Properties prop = new Properties();
            prop.load(input);

            for (String key : prop.stringPropertyNames()) {
                if (System.getProperty(key) == null && System.getenv(key) == null) {
                    System.setProperty(key, prop.getProperty(key));
                }
            }
        } catch (IOException ex) {
            throw new RuntimeException("Could not load .env file", ex);
        }
    }
}
