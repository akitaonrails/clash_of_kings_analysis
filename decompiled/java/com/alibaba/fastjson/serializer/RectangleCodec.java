package com.alibaba.fastjson.serializer;

import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.JSONException;
import com.alibaba.fastjson.parser.DefaultJSONParser;
import com.alibaba.fastjson.parser.JSONLexer;
import com.alibaba.fastjson.parser.deserializer.ObjectDeserializer;
import com.facebook.appevents.internal.ViewHierarchyConstants;
import com.smartfoxserver.v2.protocol.serialization.DefaultObjectDumpFormatter;
import java.awt.Rectangle;
import java.io.IOException;
import java.lang.reflect.Type;

/* JADX INFO: loaded from: classes.dex */
public class RectangleCodec implements ObjectSerializer, ObjectDeserializer {
    public static final RectangleCodec instance = new RectangleCodec();

    @Override // com.alibaba.fastjson.parser.deserializer.ObjectDeserializer
    public int getFastMatchToken() {
        return 12;
    }

    @Override // com.alibaba.fastjson.serializer.ObjectSerializer
    public void write(JSONSerializer jSONSerializer, Object obj, Object obj2, Type type, int i) throws IOException {
        SerializeWriter writer = jSONSerializer.getWriter();
        Rectangle rectangle = (Rectangle) obj;
        if (rectangle == null) {
            writer.writeNull();
            return;
        }
        boolean zIsEnabled = writer.isEnabled(SerializerFeature.WriteClassName);
        char c = DefaultObjectDumpFormatter.TOKEN_INDENT_OPEN;
        if (zIsEnabled) {
            writer.write(DefaultObjectDumpFormatter.TOKEN_INDENT_OPEN);
            writer.writeFieldName(JSON.DEFAULT_TYPE_KEY);
            writer.writeString(Rectangle.class.getName());
            c = ',';
        }
        writer.writeFieldValue(c, "x", rectangle.getX());
        writer.writeFieldValue(',', "y", rectangle.getY());
        writer.writeFieldValue(',', ViewHierarchyConstants.DIMENSION_WIDTH_KEY, rectangle.getWidth());
        writer.writeFieldValue(',', ViewHierarchyConstants.DIMENSION_HEIGHT_KEY, rectangle.getHeight());
        writer.write(DefaultObjectDumpFormatter.TOKEN_INDENT_CLOSE);
    }

    @Override // com.alibaba.fastjson.parser.deserializer.ObjectDeserializer
    public <T> T deserialze(DefaultJSONParser defaultJSONParser, Type type, Object obj) {
        JSONLexer lexer = defaultJSONParser.getLexer();
        if (lexer.token() == 8) {
            lexer.nextToken();
            return null;
        }
        if (lexer.token() != 12 && lexer.token() != 16) {
            throw new JSONException("syntax error");
        }
        lexer.nextToken();
        int i = 0;
        int i2 = 0;
        int i3 = 0;
        int i4 = 0;
        while (lexer.token() != 13) {
            if (lexer.token() == 4) {
                String strStringVal = lexer.stringVal();
                lexer.nextTokenWithColon(2);
                if (lexer.token() == 2) {
                    int iIntValue = lexer.intValue();
                    lexer.nextToken();
                    if (strStringVal.equalsIgnoreCase("x")) {
                        i = iIntValue;
                    } else if (strStringVal.equalsIgnoreCase("y")) {
                        i2 = iIntValue;
                    } else if (strStringVal.equalsIgnoreCase(ViewHierarchyConstants.DIMENSION_WIDTH_KEY)) {
                        i3 = iIntValue;
                    } else {
                        if (!strStringVal.equalsIgnoreCase(ViewHierarchyConstants.DIMENSION_HEIGHT_KEY)) {
                            throw new JSONException("syntax error, " + strStringVal);
                        }
                        i4 = iIntValue;
                    }
                    if (lexer.token() == 16) {
                        lexer.nextToken(4);
                    }
                } else {
                    throw new JSONException("syntax error");
                }
            } else {
                throw new JSONException("syntax error");
            }
        }
        lexer.nextToken();
        return (T) new Rectangle(i, i2, i3, i4);
    }
}
