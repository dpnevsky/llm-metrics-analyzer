public class ArgumentProbe {
    public static void main(String[] args) {
        System.out.print(args.length);
        for (String arg : args) System.out.print(":" + arg.length());
        System.out.println();
    }
}
