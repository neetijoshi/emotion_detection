<%@ page import="java.sql.*, java.util.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <title>Emotion Detection</title>
</head>
<body>

<%
    String emotionResult = null;

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String input = request.getParameter("text");
        Map<String, Double> emotionScores = new HashMap<>();

        try {
            Class.forName("com.mysql.jdbc.Driver");
            Connection conn = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/emotiondb", "root", "joshineeti"
            );

            String[] words = input.toLowerCase().split("\\s+");
            for (String word : words) {
                PreparedStatement ps = conn.prepareStatement(
                    "SELECT e.name, k.weight FROM emotion_keywords k JOIN emotions e ON k.emotion_id = e.id WHERE k.keyword = ?"
                );
                ps.setString(1, word);
                ResultSet rs = ps.executeQuery();

                while (rs.next()) {
                    String emotion = rs.getString("name");
                    double weight = rs.getDouble("weight");
                    emotionScores.put(emotion, emotionScores.getOrDefault(emotion, 0.0) + weight);
                }

                rs.close();
                ps.close();
            }

            conn.close();

            emotionResult = emotionScores.entrySet().stream()
                .max(Map.Entry.comparingByValue())
                .map(Map.Entry::getKey)
                .orElse("Neutral");

        } catch (Exception e) {
            out.println("Error: " + e.getMessage());  
            e.printStackTrace();                     
            emotionResult = "Error occurred";
        }
    }
%>

<h2>Emotion Detection</h2>
<form method="post" action="">
    <textarea name="text" rows="5" cols="50" placeholder="Enter your text here"></textarea><br>
    <input type="submit" value="Detect Emotion">
</form>

<% if (emotionResult != null) { %>
    <h3>Detected Emotion: <%= emotionResult %></h3>
<% } %>

</body>
</html>
