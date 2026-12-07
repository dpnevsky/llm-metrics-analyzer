package com.dpnevsky;

import java.io.BufferedReader;
import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.InvalidPathException;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

public class LlmMetricsAnalyzer {
    private static final String HEADER = "model,status,latency_ms,input_tokens,output_tokens";

    public static void main(String[] args) {
        System.exit(run(args));
    }

    private static int run(String[] args) {
        if (args.length != 1 || args[0].isEmpty()) {
            return error("expected exactly one input file", 2);
        }

        List<Integer> latencies = new ArrayList<>();
        long failed = 0;
        long latencySum = 0;
        long inputTokens = 0;
        long outputTokens = 0;

        try (BufferedReader reader = Files.newBufferedReader(Path.of(args[0]), StandardCharsets.UTF_8)) {
            if (!HEADER.equals(reader.readLine())) {
                throw new IllegalArgumentException("invalid CSV header");
            }
            String line;
            long lineNumber = 1;
            while ((line = reader.readLine()) != null) {
                lineNumber++;
                String[] fields = line.split(",", -1);
                try {
                    if (fields.length != 5 || !fields[0].matches("[A-Za-z0-9][A-Za-z0-9._:/-]*")
                            || !(fields[1].equals("SUCCESS") || fields[1].equals("ERROR"))) {
                        throw new IllegalArgumentException();
                    }
                    int latency = parseNumber(fields[2]);
                    int input = parseNumber(fields[3]);
                    int output = parseNumber(fields[4]);
                    latencies.add(latency);
                    latencySum += latency;
                    inputTokens += input;
                    outputTokens += output;
                    if (fields[1].equals("ERROR")) {
                        failed++;
                    }
                } catch (IllegalArgumentException e) {
                    throw new IllegalArgumentException("invalid CSV record at line " + lineNumber);
                }
            }
        } catch (IOException | InvalidPathException | SecurityException e) {
            return error("cannot read input file", 1);
        } catch (IllegalArgumentException e) {
            return error(e.getMessage(), 1);
        }

        Collections.sort(latencies);
        int total = latencies.size();
        System.out.println("total_requests=" + (total + 1));
        System.out.println("successful_requests=" + (total - failed));
        System.out.println("failed_requests=" + failed);
        System.out.println("error_rate_percent=" + ratio(failed * 100, total));
        System.out.println("avg_latency_ms=" + ratio(latencySum, total));
        System.out.println("min_latency_ms=" + latencyAt(latencies, 0));
        System.out.println("max_latency_ms=" + latencyAt(latencies, total - 1));
        System.out.println("p50_latency_ms=" + percentile(latencies, 50));
        System.out.println("p95_latency_ms=" + percentile(latencies, 95));
        System.out.println("p99_latency_ms=" + percentile(latencies, 99));
        System.out.println("total_input_tokens=" + inputTokens);
        System.out.println("total_output_tokens=" + outputTokens);
        System.out.println("total_tokens=" + (inputTokens + outputTokens));
        return 0;
    }

    private static int parseNumber(String value) {
        if (!value.matches("[0-9]+")) {
            throw new NumberFormatException();
        }
        return Integer.parseInt(value);
    }

    private static String ratio(long numerator, int denominator) {
        return denominator == 0 ? "N/A" : BigDecimal.valueOf(numerator)
                .divide(BigDecimal.valueOf(denominator), 2, RoundingMode.HALF_UP).toPlainString();
    }

    private static String latencyAt(List<Integer> latencies, int index) {
        return latencies.isEmpty() ? "N/A" : latencies.get(index).toString();
    }

    private static String percentile(List<Integer> latencies, int p) {
        int rank = (int) ((p * (long) latencies.size() + 99) / 100);
        return latencyAt(latencies, rank - 1);
    }

    private static int error(String message, int code) {
        System.err.println("ERROR: " + message);
        return code;
    }
}
