import java.sql.*;
import java.util.Scanner;
public class applicationEntreprise {

    private static Connection conn;
    private static String id_entreprise;

    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);

        if (entrepriseConnectee(scanner)) {
            System.out.println("Entreprise connectée");
            int choix = 1;

            do {
                System.out.println("1-encoder une offre de stage");
                System.out.println("2-voir les mots-clés diponibles");
                System.out.println("3-ajouter un mot-clé à une offre de stage");
                System.out.println("4-Voir ses offres de stage");
                System.out.println("5-voir les candidatures pour une offre de stage");
                System.out.println("6-sélectionner un étudiant pour une offre de stage");
                System.out.println("7-annuler une offre de stage");

                choix = scanner.nextInt();

                switch (choix) {
                    case 1:
                        encoderOffre(conn);
                        break;
                    case 2:
                        listeMotsCles(conn);
                        break;
                    case 3:
                        ajoutMotCle(conn, id_entreprise);
                        break;
                    case 4:
                        voirOffresStage(conn, id_entreprise);
                        break;
                    case 5:
                        voirCandidatures(conn);
                        break;
                    case 6:
                        selectionnerEtudiant(conn);
                        break;
                    case 7:
                        annulerOffre(conn);
                }
            } while (choix != 0);

            try {
                if (conn != null && conn.isClosed()) {
                    conn.close();
                    System.out.println("Plus connecté");
                }
            } catch (SQLException se) {
                se.printStackTrace();
            }

        } else {
            System.out.println("Connection refusée");
        }

    }

    private static boolean entrepriseConnectee(Scanner scanner) {
        System.out.println("Entrez votre ID d'entreprise");
        id_entreprise = scanner.nextLine();

        System.out.println("Entrez votre mot de passe");
        String mdp = scanner.nextLine();

        // String url="jdbc:postgresql://localhost:5432/postgres"; // pour machine perso
        String url = "jdbc:postgresql://172.24.2.6:5432/dbkylecansse";
        try {
            // conn=DriverManager.getConnection(url,"postgres","xxx"); // pour machine
            // perso
            conn = DriverManager.getConnection(url, "lioneljanssens", "YVCIZ7AKP");
            PreparedStatement ps = conn
                    .prepareStatement("SELECT id_entreprise, mdp FROM ecole.entreprises WHERE id_entreprise = ? ");
            ps.setString(1, id_entreprise);
            // ps.setString(2, mdp);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    id_entreprise = rs.getString("id_entreprise");
                    String pwd = rs.getString("mdp");
                    if (BCrypt.checkpw(mdp, pwd)) {
                        System.out.println(id_entreprise);
                        System.out.println("Connexion réussie !");
                        return true;
                    } else
                        return false;
                } else {
                    System.out.println("problème d'authentification");
                    System.exit(1);
                    return false;
                }
            }
        } catch (SQLException e) {
            System.out.println("Erreur lors de l’exécution de la requête !");
            e.printStackTrace();
            System.exit(1);
            return false;
        }
    }

    public static void encoderOffre(Connection connection) {
        Scanner scanner = new Scanner(System.in);

        String description, quadrimestre;
        System.out.println("Entrez la descritpion de l'offre");
        description = scanner.nextLine();
        System.out.println("Entrez le quadrimestre du stage (Q1/Q2)");
        quadrimestre = scanner.nextLine();

        try {
            PreparedStatement ps = connection.prepareStatement("SELECT ecole.encoder_offre(?,?,?)");
            ps.setString(1, id_entreprise);
            ps.setString(2, description);
            ps.setString(3, quadrimestre);
            ps.execute();
        } catch (SQLException se) {
            System.out.println("Erreur lors de l'insertion");
            se.printStackTrace();
            System.exit(1);
        }
    }

    public static void listeMotsCles(Connection connection) {
        String ret = "";
        try {
            Statement s = connection.createStatement();
            try (ResultSet rs = s.executeQuery("SELECT id_mot AS id_mot_cle, mot AS mot_cle FROM ecole.mots_cles;")) {
                DBTablePrinter.printResultSet(rs);
            }
        } catch (SQLException se) {
            se.printStackTrace();
            System.exit(1);
        }
    }

    public static void ajoutMotCle(Connection connection, String id_entreprise) {
        Scanner scanner = new Scanner(System.in);

        String code, motCle;
        System.out.println("Entrez le code de l'offre");
        code = scanner.nextLine();
        System.out.println("Entrez le mot-clé que vous voulez ajouter");
        motCle = scanner.nextLine();

        try {
            PreparedStatement ps = connection.prepareStatement("SELECT ecole.ajouter_mot_cle_offre(?,?,?)");
            ps.setString(1, code);
            ps.setString(2, motCle);
            ps.setString(3, id_entreprise);
            ps.execute();
        } catch (SQLException se) {
            System.out.println("Erreur lors de l'insertion");
            se.printStackTrace();
            System.exit(1);
        }
    }

    public static void voirOffresStage(Connection connection, String id_entreprise) {
        try {
            PreparedStatement ps = connection.prepareStatement("SELECT * FROM ecole.voir_offres(?)");
            ps.setString(1, id_entreprise);
            ResultSet rs = ps.executeQuery();
            DBTablePrinter.printResultSet(rs);

            // Close ResultSet and PreparedStatement
            rs.close();
            ps.close();
        } catch (SQLException se) {
            System.out.println("Erreur lors de la consultation");
            se.printStackTrace();
            System.exit(1);
        }
    }

    public static void voirCandidatures(Connection connection) {
        Scanner scanner = new Scanner(System.in);

        String codeOffre;
        System.out.println("Entrez le code de l'offre de stage");
        codeOffre = scanner.nextLine();

        try {
            PreparedStatement ps = connection.prepareStatement("SELECT * FROM ecole.voir_candidatures_offre(?)");
            ps.setString(1, codeOffre);
            ResultSet rs = ps.executeQuery();
            DBTablePrinter.printResultSet(rs);

            // Close ResultSet and PreparedStatement
            rs.close();
            ps.close();
        } catch (SQLException se) {
            System.out.println("Erreur lors de la consultation");
            se.printStackTrace();
            System.exit(1);
        }
    }

    public static void selectionnerEtudiant(Connection connection) {
        Scanner scanner = new Scanner(System.in);

        String code, etudiant;
        System.out.println("Entrez le code de l'offre");
        code = scanner.nextLine();
        System.out.println("Entrez l'adresse mail de l'étudiant sélectionné'");
        etudiant = scanner.nextLine();

        try {
            PreparedStatement ps = connection.prepareStatement("SELECT ecole.selectionner_etudiant(?,?,?)");
            ps.setString(1, code);
            ps.setString(2, etudiant);
            ps.setString(3, id_entreprise);
            ps.execute();
        } catch (SQLException se) {
            System.out.println("Erreur lors de l'insertion");
            se.printStackTrace();
            System.exit(1);
        }
    }

    public static void annulerOffre(Connection connection) {
        Scanner scanner = new Scanner(System.in);

        String codeOffre;
        System.out.println("Entrez le code de l'offre de stage");
        codeOffre = scanner.nextLine();

        try {
            PreparedStatement ps = connection.prepareStatement("SELECT ecole.annuler_offre(?,?)");
            ps.setString(1, codeOffre);
            ps.setString(2, id_entreprise);
            ps.execute();
        } catch (SQLException se) {
            System.out.println("Erreur lors de l'insertion");
            se.printStackTrace();
            System.exit(1);
        }
    }
}