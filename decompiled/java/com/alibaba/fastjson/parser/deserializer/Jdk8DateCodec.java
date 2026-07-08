package com.alibaba.fastjson.parser.deserializer;

import androidx.tracing.Trace$$ExternalSyntheticApiModelOutline0;
import com.alibaba.fastjson.parser.DefaultJSONParser;
import com.alibaba.fastjson.parser.JSONLexer;
import com.alibaba.fastjson.serializer.JSONSerializer;
import com.alibaba.fastjson.serializer.ObjectSerializer;
import com.alibaba.fastjson.serializer.SerializeWriter;
import java.io.IOException;
import java.lang.reflect.Type;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.OffsetDateTime;
import java.time.OffsetTime;
import java.time.Period;
import java.time.ZoneId;
import java.time.ZonedDateTime;

/* JADX INFO: loaded from: classes.dex */
public class Jdk8DateCodec implements ObjectSerializer, ObjectDeserializer {
    public static final Jdk8DateCodec instance = new Jdk8DateCodec();

    @Override // com.alibaba.fastjson.parser.deserializer.ObjectDeserializer
    public int getFastMatchToken() {
        return 4;
    }

    @Override // com.alibaba.fastjson.parser.deserializer.ObjectDeserializer
    public <T> T deserialze(DefaultJSONParser defaultJSONParser, Type type, Object obj) {
        JSONLexer lexer = defaultJSONParser.getLexer();
        if (lexer.token() == 4) {
            String strStringVal = lexer.stringVal();
            lexer.nextToken();
            if (type == Trace$$ExternalSyntheticApiModelOutline0.m249m$1()) {
                return (T) LocalDateTime.parse(strStringVal);
            }
            if (type == Trace$$ExternalSyntheticApiModelOutline0.m$7()) {
                return (T) LocalDate.parse(strStringVal);
            }
            if (type == Trace$$ExternalSyntheticApiModelOutline0.m$8()) {
                return (T) LocalTime.parse(strStringVal);
            }
            if (type == Trace$$ExternalSyntheticApiModelOutline0.m$9()) {
                return (T) ZonedDateTime.parse(strStringVal);
            }
            if (type == Trace$$ExternalSyntheticApiModelOutline0.m$10()) {
                return (T) OffsetDateTime.parse(strStringVal);
            }
            if (type == Trace$$ExternalSyntheticApiModelOutline0.m$2()) {
                return (T) OffsetTime.parse(strStringVal);
            }
            if (type == Trace$$ExternalSyntheticApiModelOutline0.m$3()) {
                return (T) ZoneId.of(strStringVal);
            }
            if (type == Trace$$ExternalSyntheticApiModelOutline0.m$4()) {
                return (T) Period.parse(strStringVal);
            }
            if (type == Trace$$ExternalSyntheticApiModelOutline0.m$5()) {
                return (T) Duration.parse(strStringVal);
            }
            if (type == Trace$$ExternalSyntheticApiModelOutline0.m$6()) {
                return (T) Instant.parse(strStringVal);
            }
            return null;
        }
        throw new UnsupportedOperationException();
    }

    @Override // com.alibaba.fastjson.serializer.ObjectSerializer
    public void write(JSONSerializer jSONSerializer, Object obj, Object obj2, Type type, int i) throws IOException {
        SerializeWriter writer = jSONSerializer.getWriter();
        if (obj == null) {
            writer.writeNull();
        } else {
            writer.writeString(obj.toString());
        }
    }
}
