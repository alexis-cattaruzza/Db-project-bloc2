import java.sql.*;
import java.util.Locale;
import java.util.Scanner;

public class applicationEtudiant {
    private static final String URL = "jdbc:postgresql://localhost:5432/projet_Sql";
    //private static final String URL = "jdbc:postgresql://172.24.2.6:5432/dbkylecansse";
    private static final String USER = "postgres";
    //private static final String USER = "alexiscattaruzza";
    private static final String PASSWORD = "Supergrav4#";
    //private static final String PASSWORD = "ZVN3ATY08";
    private static int id_etudiant;
    private static String semestre_etudiant;

    public static void main(String[] args) {
        try {
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            System.out.println("Driver PostgreSQL manquant !");
            System.exit(1);
        }

        try ( Connection conn = DriverManager.getConnection(URL, USER, PASSWORD)) {
            System.out.println("Connexion établie avec succès...");
            while(true) {

                if(connecterUtilisateur(conn)) {
                    int choix = 1;
                    Scanner scanner = new Scanner(System.in);

                    do {
                        afficherMenu();
                        choix = scanner.nextInt();

                        switch (choix) {
                            case 1:
                                voirOffresStagesValidees(conn);
                                break;
                            case 2:
                                rechercherOffreParMotCle(conn);
                                break;
                            case 3:
                                poserCandidature(conn);
                                break;
                            case 4:
                                voirOffresStagesEnCours(conn);
                                break;
                            case 5:
                                annulerCandidature(conn);
                                break;
                            case 6:
                                deconnecterUtilisateur(conn);
                                break;
                        }
                    } while (choix != 0 && choix < 7);
                }else {
                    System.out.println("Connexion échoué. Programme terminé");
                    break;
                }
            }
        }
        catch (SQLException e) {
            System.out.println("Impossible de joindre le serveur !");
            e.printStackTrace();
            System.exit(1);
        }
    }

    private static void deconnecterUtilisateur(Connection conn) {
        System.out.println("Déconnexion réussie");
        id_etudiant = 0;
        semestre_etudiant = null;
        connecterUtilisateur(conn);
    }

    private static boolean connecterUtilisateur(Connection conn) {
        if(id_etudiant!=0 && semestre_etudiant != null){
            System.out.println("Utilisateur déjà connecté");
            return true;
        }
        Scanner scanner = new Scanner(System.in);
        System.out.println("Veuillez vous connecter :");

        System.out.print("Email de l'étudiant : ");
        String email = scanner.nextLine();

        System.out.print("Mot de passe : ");
        String motDePasse = scanner.nextLine();

        String query = "SELECT COUNT(*), semestre, id_etudiant, mdp FROM ecole.etudiants WHERE adresse_mail = ? GROUP BY semestre, id_etudiant;";
        try (PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setString(1, email);
            //ps.setString(2, motDePasse);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next() && rs.getInt(1) > 0) {
                    semestre_etudiant = rs.getString("semestre");
                    id_etudiant = rs.getInt("id_etudiant");
                    System.out.println(semestre_etudiant);
                    System.out.println(id_etudiant);
                    String pwd = rs.getString("mdp");
                    if(BCrypt.checkpw(motDePasse,pwd)) {
                        System.out.println("Connexion réussie !");
                        return true;
                    } else
                        return false;
                } else {
                    System.out.println("Email ou mot de passe incorrect.");
                    return false;
                }
            }
        } catch (SQLException e) {
            gestionErreur(e);
            return false;
        }
    }

    private static void afficherMenu() {
        System.out.println("1-Voir les offres de stages dans l'état validé");
        System.out.println("2-Rechercher une offre de stage par mot-clé");
        System.out.println("3-Poser une candidature");
        System.out.println("4-Voir les offres de stages pour lesquels l’étudiant a posé sa candidature");
        System.out.println("5-Annuler une candidature");
        System.out.println("6-Déconnecter l'étudiant");
        System.out.println("0-Quitter");
        System.out.println("Votre choix : ");
    }

    private static void voirOffresStagesValidees(Connection conn) {
        System.out.println("Voici les offres de stages pour votre semestre : " + semestre_etudiant);

        String query = "SELECT * FROM ecole.voir_offres_validees(?)";

        try (PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setString(1, semestre_etudiant);

            try (ResultSet rs = ps.executeQuery()) {
                DBTablePrinter.printResultSet(rs);
            }
        } catch (SQLException se) {
            gestionErreur(se);
        }
    }

    private static void rechercherOffreParMotCle(Connection conn) {
        Scanner scn = new Scanner(System.in);
        System.out.println("Entrez le mot_cle que vous voulez chercher : ");
        String mot_cle = scn.nextLine();
        System.out.println("Voici les offres de stages pour votre semestre : " + semestre_etudiant);

        String query = "SELECT * FROM ecole.rechercher_offre_par_mot_cle(?,?)";

        try (PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setString(1, mot_cle);
            ps.setString(2, semestre_etudiant);

            try (ResultSet rs = ps.executeQuery()) {
               DBTablePrinter.printResultSet(rs);
            }
        } catch (SQLException se) {
            gestionErreur(se);
        }
    }

    private static void poserCandidature(Connection conn) {
        Scanner scn = new Scanner(System.in);
        String  motivation, code_offre;
        System.out.println();
        System.out.println("Entrez le code de l'offre de stage : ");
        code_offre = scn.nextLine();
        System.out.println("Entrez votre motivation pour ce stage : ");
        motivation = scn.nextLine();

        String query = "SELECT ecole.poser_candidatures(?::integer, ?, ?)";

        try (PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setInt(1, id_etudiant);
            ps.setString(2, code_offre);
            ps.setString(3, motivation);

            ps.execute();

            System.out.println("Candidature posée avec succès !");
        } catch (SQLException se) {
            if (se.getMessage().contains("L'offre de stage avec le code")) {
                System.out.println("Impossible de poser une candidature. L'offre de stage n'existe pas.");
            } else if (se.getMessage().contains("Impossible de poser une candidature car déjà une candidature pour ce stage")) {
                System.out.println("Impossible de poser une candidature car déjà une candidature pour ce stage");
            } else if (se.getMessage().contains("Impossible de poser candidature car offre pas validée")) {
                System.out.println("Impossible de poser une candidature car l' offre n'est pas validée");
            } else if (se.getMessage().contains("Impossible de poser candidature car mauvais semestre")) {
                System.out.println("Impossible de poser une candidature car le semestre n'est pas le bon !");
            } else if (se.getMessage().contains("Impossible car déjà une candidature acceptée")) {
                System.out.println("Impossible car déjà une candidature acceptée");
            } else {
                gestionErreur(se);
            }
        }
    }

    private static void voirOffresStagesEnCours(Connection conn) {

        String query = "SELECT * FROM ecole.get_offres_etudiant(?)";

        try (PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setInt(1, id_etudiant);

            try (ResultSet rs = ps.executeQuery()) {
                DBTablePrinter.printResultSet(rs);
            }
        } catch (SQLException se) {
            gestionErreur(se);
        }
    }

    private static void annulerCandidature(Connection conn) {
        Scanner scn = new Scanner(System.in);
        System.out.println("Entrez le code de l'offre dont vous voulez annuler votre candidature : ");
        String code_offre = scn.nextLine();

        String query = "SELECT * FROM ecole.annuler_candidatures(?,?)";

        try (PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setString(1, code_offre);
            ps.setInt(2, id_etudiant);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    boolean annulationEchouee = rs.getBoolean("annulation_echouee");
                    if (annulationEchouee) {
                        System.out.println("Impossible d'annuler la candidature. Elle n'existe pas ou n'est pas en attente.");
                    } else {
                        System.out.println("Candidature annulée avec succès !");
                    }
                }
            }
        } catch (SQLException se) {
            gestionErreur(se);
        }
    }

    private static void afficherResultats(ResultSet rs) throws SQLException {
        while (rs.next()) {
            System.out.println("Code: " + rs.getString("code_offre"));
            System.out.println("Entreprise: " + rs.getString("nom_entreprise"));
            System.out.println("Adresse: " + rs.getString("adresse_entreprise"));
            System.out.println("Description: " + rs.getString("description_offre"));
            System.out.println("Mots-clés: " + rs.getString("mots_cles"));
            System.out.println("-----------");
        }
    }

    private static void gestionErreur(SQLException se) {
        System.out.println("Erreur lors de l’exécution de la requête !");
        se.printStackTrace();
        System.exit(1);
    }
}