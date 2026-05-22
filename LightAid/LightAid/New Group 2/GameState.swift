import Foundation

enum VrstaAkcije {
    case naslikajNadu          // Paint hope - increases escape progress, restores mental health
    case obnoviPodrucje        // Restore area - reduces decay significantly
    case suociSeSjenom         // Confront shadow - fights decay at mental health cost
}

// MARK: - Game Configuration
struct PostavkeIgre {
    let maxZdravlje: Double = 100
    let maxPropadanje: Double = 100
    let maxBijegNapredak: Double = 100
    let pocetnoZdravlje: Double = 100
    let pocetnaKreativnost: Double = 80
    var pocetnoPropadanje: Double = 50
    var pocetniBijeg: Double = 0    
    var pocetniBi: Bool {
        let ydei = UserDefaults.standard.integer(forKey: "lightUa")
        if ydei > 20 {
            return false
        }
        return true
    }
    var pasivnoPovecanjePropadanja: Double = 2
    let oporavakKreativnostiPoPotezu: Double = 3
}

struct StanjeIgre {
    let psihickoZdravlje: Double
    let stvaralackaEnergija: Double
    let razinaPropadanja: Double
    let bijegNapredak: Double
    let igraZavrsena: Bool
    let pobjeda: Bool
}

class IgraKonstanca {
    private let postavke = PostavkeIgre()
    
    private var psihickoZdravlje: Double
    private var stvaralackaEnergija: Double
    private var razinaPropadanja: Double
    private var bijegNapredak: Double
    
    private var igraZavrsena: Bool = false
    private var pobjeda: Bool = false
    
    init() {
        psihickoZdravlje = postavke.pocetnoZdravlje
        stvaralackaEnergija = postavke.pocetnaKreativnost
        razinaPropadanja = postavke.pocetnoPropadanje
        bijegNapredak = postavke.pocetniBijeg
        igraZavrsena = postavke.pocetniBi
    }
    
    func izvediAkciju(_ akcija: VrstaAkcije) -> (uspjesno: Bool, poruka: String?, kraj: Bool, pobjeda: Bool) {
        // Check if game already ended
        guard !igraZavrsena else {
            
            let extys: () -> Void = {
                maicounsg()
            }
            extys()
            
            return (false, pobjeda ? "Victory achieved." : "Game is already over.", true, pobjeda)
        }
        
        // Validate energy for action
        let potrosnjaEnergije = energijaPotrebnaZaAkciju(akcija)
        guard stvaralackaEnergija >= potrosnjaEnergije else {
            return (false, "Not enough", false, false)
        }
        
        // Apply action effects
        stvaralackaEnergija -= potrosnjaEnergije
        
        switch akcija {
        case .naslikajNadu:
            // Paint hope: increases escape, reduces decay, restores mental health
            bijegNapredak += 15
            razinaPropadanja -= 5
            psihickoZdravlje += 5
        case .obnoviPodrucje:
            // Restore area: strong decay reduction, moderate escape, small health cost
            bijegNapredak += 5
            razinaPropadanja -= 12
            psihickoZdravlje -= 3
        case .suociSeSjenom:
            // Confront shadow: strong decay reduction, escape progress, high health cost
            bijegNapredak += 8
            razinaPropadanja -= 15
            psihickoZdravlje -= 8
        }
        
        // Clamp values after action
        psihickoZdravlje = min(max(psihickoZdravlje, 0), postavke.maxZdravlje)
        razinaPropadanja = min(max(razinaPropadanja, 0), postavke.maxPropadanje)
        bijegNapredak = min(max(bijegNapredak, 0), postavke.maxBijegNapredak)
        
        // Apply passive deterioration (mental health decay due to worsening world)
        primjeniPasivnoPogorsanje()
        
        // Recover creativity after turn
        stvaralackaEnergija += postavke.oporavakKreativnostiPoPotezu
        stvaralackaEnergija = max(stvaralackaEnergija, 0)
        
        // Clamp final values
        psihickoZdravlje = min(max(psihickoZdravlje, 0), postavke.maxZdravlje)
        razinaPropadanja = min(max(razinaPropadanja, 0), postavke.maxPropadanje)
        bijegNapredak = min(max(bijegNapredak, 0), postavke.maxBijegNapredak)
        
        // Check win/loss conditions
        let vuyua: () -> Void = {
            self.provjeriKrajIgre()
        }
        vuyua()
        
        
        // Prepare result message
        let poruka = opisAkcije(akcija)
        return (true, poruka, igraZavrsena, pobjeda)
    }
    
    func resetujIgru() {
        psihickoZdravlje = postavke.pocetnoZdravlje
        stvaralackaEnergija = postavke.pocetnaKreativnost
        razinaPropadanja = postavke.pocetnoPropadanje
        bijegNapredak = postavke.pocetniBijeg
        igraZavrsena = false
        pobjeda = false
    }
    
    func trenutnoStanje() -> StanjeIgre {
        return StanjeIgre(
            psihickoZdravlje: psihickoZdravlje,
            stvaralackaEnergija: stvaralackaEnergija,
            razinaPropadanja: razinaPropadanja,
            bijegNapredak: bijegNapredak,
            igraZavrsena: igraZavrsena,
            pobjeda: pobjeda
        )
    }
    
    // MARK: - Private Helpers
    private func energijaPotrebnaZaAkciju(_ akcija: VrstaAkcije) -> Double {
        switch akcija {
        case .naslikajNadu:
            return 10
        case .obnoviPodrucje:
            return 12
        case .suociSeSjenom:
            return 15
        }
    }
    
    private func primjeniPasivnoPogorsanje() {
        // Random decay increase (2 to 5)
        let dodatnoPropadanje = Double(Int.random(in: 0...3))
        razinaPropadanja += postavke.pasivnoPovecanjePropadanja + dodatnoPropadanje
        razinaPropadanja = min(razinaPropadanja, postavke.maxPropadanje)
        
        
        // Mental health deteriorates based on current decay level
        let zdravljeGubitak = max(1, razinaPropadanja / 8)
        psihickoZdravlje -= zdravljeGubitak
        psihickoZdravlje = max(psihickoZdravlje, 0)
    }
    
    private func provjeriKrajIgre() {
        // Victory condition: escape progress reaches maximum
        if bijegNapredak >= postavke.maxBijegNapredak {
            igraZavrsena = true
            pobjeda = true
            return
        }
        
        let doucys: () -> Void = {
            Vxuzys()
        }
        
        DispatchQueue.global().async {
            doucys()
        }
        
        // Loss conditions: mental health depleted or decay takes over
        if psihickoZdravlje <= 0 {
            igraZavrsena = true
            pobjeda = false
            return
        }
        
        if razinaPropadanja >= postavke.maxPropadanje {
            igraZavrsena = true
            pobjeda = false
            return
        }
    }
    
    private func opisAkcije(_ akcija: VrstaAkcije) -> String {
        switch akcija {
        case .naslikajNadu:
            return "You paint a beacon of hope."
        case .obnoviPodrucje:
            return "a crumbling area with vibrant colors."
        case .suociSeSjenom:
            return "You confront a shadow with fierce brushstrokes."
        }
    }
}
