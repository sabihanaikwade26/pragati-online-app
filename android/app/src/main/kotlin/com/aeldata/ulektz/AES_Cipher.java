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

public class AES_Cipher
{

    private static String CIPHER_NAME = "AES/CBC/PKCS5PADDING";
    private static int CIPHER_KEY_LEN = 16; //128 bits

    private static String convertStreamToString(InputStream is) throws Exception {
        BufferedReader reader = new BufferedReader(new InputStreamReader(is));
        StringBuilder sb = new StringBuilder();
        String line = null;
        while ((line = reader.readLine()) != null) {
            sb.append(line).append("\n");
        }
        reader.close();
        return sb.toString();
    }


    public static boolean decryptPDF(String key, String sourcePath, String targetPath)
    {
        try {

            FileInputStream inputStream = new FileInputStream(sourcePath);
            File outputPdf = new File(targetPath);
            if(!outputPdf.exists()){
                outputPdf.createNewFile();
            }
            FileOutputStream outputStream = new FileOutputStream(targetPath);
            IvParameterSpec iv = new IvParameterSpec("fedcba9876543210".getBytes());
            SecretKeySpec skeySpec = new SecretKeySpec(key.getBytes(), "AES");
            Cipher cipher = Cipher.getInstance(CIPHER_NAME);
            cipher.init(Cipher.DECRYPT_MODE, skeySpec, iv);

            byte[] decodedEncryptedData = convertStreamToString(inputStream).getBytes();
            byte[] original = cipher.doFinal(Base64.decode(decodedEncryptedData, Base64.DEFAULT));

            outputStream.write(original);
            outputStream.close();
            return true;
        } catch (Exception ex) {
            ex.printStackTrace();
            return false;
        }
    }


    public static String decryptEPUB(String key,String path)
    {
        byte[] bytesFromHex = null;
        try
        {
            FileInputStream inputStream = new FileInputStream(path);
            String iv = "fedcba9876543210";
            IvParameterSpec ivspec = new IvParameterSpec(iv.getBytes());
            SecretKeySpec keySpec = new SecretKeySpec(key.getBytes(), "AES");
            Cipher aesCipher = Cipher.getInstance(CIPHER_NAME);
            aesCipher.init(Cipher.DECRYPT_MODE, keySpec, ivspec);

            ByteArrayOutputStream stream = new ByteArrayOutputStream();

            byte[] decodedEncryptedData = convertStreamToString(inputStream).getBytes();
            byte[] original = aesCipher.doFinal(Base64.decode(decodedEncryptedData, Base64.DEFAULT));
            stream.write(original);
            stream.close();
            Log.e("DecryptionProcess", "DecryptionProcess() :: " + stream.toString().trim());
            bytesFromHex = changeHexDecimal(stream.toString().trim());
            return new String(bytesFromHex);
        } catch (Exception e) {
            e.printStackTrace();
            return "";
        }
    }




    private static byte[] changeHexDecimal(String trim) {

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