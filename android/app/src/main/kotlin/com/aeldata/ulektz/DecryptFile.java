package com.aeldata.ulektz;

import android.os.Environment;
import android.util.Base64;
import android.util.Log;

import org.bouncycastle.crypto.BufferedBlockCipher;
import org.bouncycastle.crypto.CipherParameters;
import org.bouncycastle.crypto.InvalidCipherTextException;
import org.bouncycastle.crypto.engines.AESEngine;
import org.bouncycastle.crypto.modes.CBCBlockCipher;
import org.bouncycastle.crypto.paddings.PaddedBufferedBlockCipher;
import org.bouncycastle.crypto.params.KeyParameter;
import org.bouncycastle.crypto.params.ParametersWithIV;
import org.bouncycastle.util.Arrays;

import java.io.BufferedReader;
import java.io.ByteArrayOutputStream;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.math.BigInteger;
import java.util.Locale;
import javax.crypto.Cipher;
import javax.crypto.spec.IvParameterSpec;
import javax.crypto.spec.SecretKeySpec;

public class DecryptFile
{

    public static String run(String key, String sourcePath)
    {
        // Encryption using openSSL
        byte[] bytesFromHex = null;
        String output = "";
        try {
            InputStream is = new FileInputStream(sourcePath);
            ByteArrayOutputStream baos = new ByteArrayOutputStream();
            int b;
            while ((b = is.read()) != -1) {
                baos.write(b);
            }
            byte[] fileBytes = baos.toByteArray();
            String r = new String(decipher(key.getBytes(), Base64.decode(String.valueOf(baos),Base64.DEFAULT)));
            bytesFromHex = changeHexDecimal(r);
            String multi = new String(bytesFromHex);
            return multi;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return output;
        // Old Encryption (mcrypt)
        /*byte[] bytesFromHex = null;
        try
        {
            FileInputStream inputStream = new FileInputStream(sourcePath);
            String iv = "fedcba9876543210";
            IvParameterSpec ivspec = new IvParameterSpec(iv.getBytes());
            SecretKeySpec keySpec = new SecretKeySpec(key.getBytes(), "AES");
            Cipher aesCipher = Cipher.getInstance("AES/CBC/NoPadding");
            aesCipher.init(Cipher.DECRYPT_MODE, keySpec, ivspec);

            ByteArrayOutputStream stream = new ByteArrayOutputStream();
            byte[] buffer = new byte[2048];
            int bytesRead;
            while ((bytesRead = inputStream.read(buffer)) != -1) {
                stream.write(aesCipher.update(buffer, 0, bytesRead));
            }

            stream.write(aesCipher.doFinal());
            stream.flush();
            System.gc();
            Log.e("DecryptionProcess", "DecryptionProcess() :: " + stream.toString().trim());
            bytesFromHex = changeHexDecimal(stream.toString().trim());
            return new String(bytesFromHex);
        } catch (Exception e) {
            e.printStackTrace();
            return "";
        }*/
    }
    private static byte[] decipher(byte[] pwd, byte[] src)
    {
        byte[] salt = Arrays.copyOfRange(src, 8, 16); // 0..7 is "SALTED__", 8..15 is the salt
        try
        {
            String iv = "fedcba9876543210";
            BufferedBlockCipher cipher = new PaddedBufferedBlockCipher(new CBCBlockCipher(new AESEngine()));
            CipherParameters params = new ParametersWithIV(new KeyParameter(pwd), iv.getBytes());
            cipher.reset();
            cipher.init(false, params);
            byte[] output = new byte[cipher.getOutputSize(src.length)];
            int plaintextLength = cipher.processBytes(src, 0, src.length, output, 0);
            plaintextLength += cipher.doFinal(output, plaintextLength);
            byte[] result = new byte[plaintextLength];
            System.arraycopy(output, 0, result, 0, result.length);
            return result;
        }
        catch (InvalidCipherTextException e)
        {
            System.err.println("Error: Cipher Decryption failed ");
            return null;
        }
        catch (RuntimeException e)
        {
            System.err.println("Error: Decryption failed");
            return null;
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
