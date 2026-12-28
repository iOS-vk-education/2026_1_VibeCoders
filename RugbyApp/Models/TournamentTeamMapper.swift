import Foundation

enum TournamentTeamMapper {

    static func team(for sourceName: String) -> Team? {

        let normalized = sourceName
            .lowercased()
            .filter { $0.isLetter || $0.isNumber }

        switch normalized {

        case "динамо", "мардинамо":
            return MatchesData.dinamo

        case "стрела", "стрелаакбарс":
            return MatchesData.strela

        case "енисей", "енисейстм", "енисейстмм":
            return MatchesData.enisej

        case "красныйяр", "красныйярм":
            return MatchesData.krasnyjYar

        case "кубань", "сккккубань", "сскккубань":
            return MatchesData.kuban

        case "вва", "вваподмосковье", "вваподмосковьем":
            return MatchesData.vva

        case "липецк":
            return MatchesData.lipeck

        case "таганрог":
            return MatchesData.rog

        case "застава", "застава7":
            return MatchesData.zastava

        case "шторм", "балтийскийшторм":
            return MatchesData.shtorm

        case "локомотив", "локомотивм":
            return MatchesData.lokomotiv

        case "слава", "славамар", "марслава":
            return MatchesData.slava

        case "мгту":
            return MatchesData.mgtu

        case "ротор":
            return MatchesData.rotor

        case "спартак":
            return MatchesData.spartak

        case "цска":
            return MatchesData.cska

        case "приморец":
            return MatchesData.primorets

        case "краснодар":
            return MatchesData.krasnodar

        case "мар":
            return MatchesData.mar

        case "химик":
            return MatchesData.himik

        case "сибирь":
            return MatchesData.sibir

        case "мсрт":
            return MatchesData.msrt

        case "университет":
            return MatchesData.universitet

        case "спб", "сборнаясанктпетербурга":
            return MatchesData.spb

        default:
            print("Не удалось определить команду из таблицы: \(sourceName)")
            return nil
        }
    }
}
