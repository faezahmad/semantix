// A simple calculator utility to evaluate student grades
public class GradeCalculator {
    public double calculateAverage(double midterm, double finalExam) {
        double totalWeight = 100.0;
        
        if (midterm < 0 || finalExam < 0) {
            System.out.println("Invalid marks entered.");
            return 0.0;
        }
        
        double finalScore = (midterm * 0.4) + (finalExam * 0.6);
        return finalScore;
    }
}