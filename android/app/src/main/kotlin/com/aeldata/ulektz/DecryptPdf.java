package com.aeldata.ulektz;

import android.util.Base64;
import android.util.Log;

import java.io.BufferedReader;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.InputStreamReader;

import javax.crypto.Cipher;
import javax.crypto.spec.IvParameterSpec;
import javax.crypto.spec.SecretKeySpec;

public class DecryptPdf
{

    public static boolean run(String key, String sourcePath, String targetPath)
    {
        byte[] bytesFromHex = null;

        try {
            FileInputStream inputStream = new FileInputStream(sourcePath);
            File outputPdf = new File(targetPath);
            if(!outputPdf.exists())
            {
                outputPdf.createNewFile();
            }
            FileOutputStream outputStream = new FileOutputStream(targetPath);

            String iv = "fedcba9876543210";
            IvParameterSpec ivspec = new IvParameterSpec(iv.getBytes());
            SecretKeySpec keySpec = new SecretKeySpec(key.getBytes(), "AES");
            Cipher aesCipher = Cipher.getInstance("AES/CBC/NoPadding");
            aesCipher.init(Cipher.DECRYPT_MODE, keySpec, ivspec);

            ByteArrayOutputStream stream = new ByteArrayOutputStream();
            byte[] buffer = new byte[2048];
            int bytesRead;
            while ((bytesRead = inputStream.read(buffer)) != -1)
            {
                stream.write(aesCipher.update(buffer, 0, bytesRead));
            }
            stream.write(aesCipher.doFinal());
            stream.flush();
            System.gc();
            Log.e("DecryptionProcess", "DecryptionProcess() :: " + stream.toString().trim());
            bytesFromHex = changeHexDecimal(stream.toString().trim());
            outputStream.write(bytesFromHex);
            outputStream.close();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public static byte[] changeHexDecimal(String trim) {

        if (trim == null) {
            return null;
        } else if (trim.length() < 2) {
            return null;
        } else {
            int len = trim.length() / 2;
            byte[] buffer = new byte[len];
            for (int i = 0; i < len; i++) {
                buffer[i] = (byte) Integer.parseInt(
                        trim.substring(i * 2, i * 2 + 2), 16);
            }
            return buffer;
        }
    }

}
