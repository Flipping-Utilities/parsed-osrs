local p = {}

function p.main(frame)
  local args = frame:getParent().args
  local boss = tonumber(args.boss)
  -- return tableToString(args)
  if boss == 0 then
    return Araxxi(args)
  elseif boss == 1 then
    return Barrows(args)
  elseif boss == 2 then
    return BarrowsRiseOfTheSix(args)
  elseif boss == 3 then
    return CommanderZilyana(args)
  elseif boss == 4 then
    return CorporealBeast(args)
  elseif boss == 5 then
    return DagannothKings(args)
  elseif boss == 6 then
    return GeneralGraardor(args)
  elseif boss == 7 then
    return GiantMole(args)
  elseif boss == 8 then
    return Gregorovic(args)
  elseif boss == 9 then
    return Helwyr(args)
  elseif boss == 10 then
    return KalphiteKing(args)
  elseif boss == 11 then
    return KalphiteQueen(args)
  elseif boss == 12 then
    return KingBlackDragon(args)
  elseif boss == 13 then
    return KreeArra(args)
  elseif boss == 14 then
    return KRilTsutsaroth(args)
  elseif boss == 15 then
    return Legiones(args)
  elseif boss == 16 then
    return Nex(args)
  elseif boss == 17 then
    return NexAngelOfDeath(args)
  elseif boss == 18 then
    return QueenBlackDragon(args)
  elseif boss == 19 then
    return TheMagister(args)
  elseif boss == 20 then
    return TwinFuries(args)
  elseif boss == 21 then
    return TzHaar(args)
  elseif boss == 22 then
    return VindictaGorvek(args)
  elseif boss == 23 then
    return Vorago(args)
  end
end

function Araxxi(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local enrageKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialDuo = tonumber(args.duo)
  local initialAraxxorStyle = tonumber(args.araxxorStyle)
  local initialResetEnrage = tonumber(args.resetEnrage)
  local initialAraxytePheromone = tonumber(args.araxytePheromone)
  local initialSpiderLeg = tonumber(args.spiderLegTop) + tonumber(args.spiderLegMiddle) + tonumber(args.spiderLegBottom)
  local initialAraxxisFang = tonumber(args.araxxisFang)
  local initialAraxxisWeb = tonumber(args.araxxisWeb)
  local initialAraxxisEye = tonumber(args.araxxisEye)
  local initialAraxytePet = tonumber(args.araxytePet)
  local initialAraxyteEgg = tonumber(args.araxyteEgg)
  local araxytePheromone = initialAraxytePheromone--Araxyte pheromone 1/50 to 1/35 from 0 to 300 enrage
  local spiderLeg = initialSpiderLeg--Spider leg top 1/40 or 1/70 in duo, Spider leg middle 1/40 or 1/70 in duo, Spider leg bottom 1/40 or 1/70 in duo
  local araxxisFang = initialAraxxisFang--Araxxi's fang 1/120 or 1/200 in duo
  local araxxisWeb = initialAraxxisWeb--Araxxi's web 1/120 or 1/200 in duo
  local araxxisEye = initialAraxxisEye--Araxxi's eye 1/120 or 1/200 in duo
  local araxytePet = initialAraxytePet--Araxyte pet 1/1000 to 1/500 from 0 to 500 enrage gained within the kill
  local araxyteEgg = initialAraxyteEgg--Araxyte egg 1/500 with a threshold of 200
  local enrage = 0
  local enrageP4 = tonumber(args.enrageP4)
  math.randomseed(os.time())
  for i=1,kills do
    if initialResetEnrage > 0 and enrageKillCount >= initialResetEnrage then
      enrageKillCount = 0
      enrage = 0
    end
    local araxytePheromoneRNG = math.random(1, 50 - (enrage / 20))
    local spiderLegRNG = 0
    local araxxisFangWebEyeRNG = 0
    if initialDuo == 1 then
      spiderLegRNG = math.random(1, 70)
      araxxisFangWebEyeRNG = math.random(1, 200)
    else
      spiderLegRNG = math.random(1, 40)
      araxxisFangWebEyeRNG = math.random(1, 120)
    end
    local araxytePetRNG = math.random(1, 1000 - enrageP4)
    if araxytePheromoneRNG == 1 then
      araxytePheromone = araxytePheromone + 1
    end
    if spiderLegRNG == 1 then
      spiderLeg = spiderLeg + 1
    end
    if araxxisFangWebEyeRNG == 1 then
      local araxxorStyleRNG = math.random(1, 4)
      if initialAraxxorStyle == 0 then
        if araxxorStyleRNG >= 1 and araxxorStyleRNG <= 2 then
          araxxisFang = araxxisFang + 1
        elseif araxxorStyleRNG == 3 then
          araxxisWeb = araxxisWeb + 1
        elseif araxxorStyleRNG == 4 then
          araxxisEye = araxxisEye + 1
        end
      elseif initialAraxxorStyle == 1 then
        if araxxorStyleRNG >= 1 and araxxorStyleRNG <= 2 then
          araxxisWeb = araxxisWeb + 1
        elseif araxxorStyleRNG == 3 then
          araxxisFang = araxxisFang + 1
        elseif araxxorStyleRNG == 4 then
          araxxisEye = araxxisEye + 1
        end
      elseif initialAraxxorStyle == 2 then
        if araxxorStyleRNG >= 1 and araxxorStyleRNG <= 2 then
          araxxisEye = araxxisEye + 1
        elseif araxxorStyleRNG == 3 then
          araxxisFang = araxxisFang + 1
        elseif araxxorStyleRNG == 4 then
          araxxisWeb = araxxisWeb + 1
        end
      end
    end
    if araxytePetRNG == 1 then
      araxytePet = araxytePet + 1
    end
    if araxytePet >= 1 then
      araxyteEgg = araxyteEgg + petRNG(500, 200, killCount)
    end
    killCount = killCount + 1
    if araxytePheromone >= 1 and spiderLeg >= 3 and araxxisFang >= 1 and araxxisWeb >= 1 and araxxisEye >=1 and araxytePet >= 1 and araxyteEgg >= 2 then
      killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
      araxytePheromone = initialAraxytePheromone
      spiderLeg = initialSpiderLeg
      araxxisFang = initialAraxxisFang
      araxxisWeb = initialAraxxisWeb
      araxxisEye = initialAraxxisEye
      araxytePet = initialAraxytePet
      araxyteEgg = initialAraxyteEgg
    end
    enrageKillCount = enrageKillCount + 1
    if enrage < 300 then
      enrage = enrage + 20
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function Barrows(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialVeracTheDefiled = tonumber(args.veracTheDefiled)
  local initialDharokTheWretched = tonumber(args.dharokTheWretched)
  local initialToragTheCorrupted = tonumber(args.toragTheCorrupted)
  local initialGuthanTheInfested = tonumber(args.guthanTheInfested)
  local initialKarilTheTainted = tonumber(args.karilTheTainted)
  local initialAhrimTheBlighted = tonumber(args.ahrimTheBlighted)
  local initialAkrisaeTheDoomed = tonumber(args.akrisaeTheDoomed)
  local initialLinzaTheDisgraced = tonumber(args.linzaTheDisgraced)
  local initialVeracsFlail = tonumber(args.veracsFlail)
  local initialVeracsHelm = tonumber(args.veracsHelm)
  local initialVeracsBrassard = tonumber(args.veracsBrassard)
  local initialVeracsPlateskirt = tonumber(args.veracsPlateskirt)
  local initialDharoksGreataxe = tonumber(args.dharoksGreataxe)
  local initialDharoksHelm = tonumber(args.dharoksHelm)
  local initialDharoksPlatebody = tonumber(args.dharoksPlatebody)
  local initialDharoksPlatelegs = tonumber(args.dharoksPlatelegs)
  local initialToragsHammer = tonumber(args.toragsHammer)
  local initialToragsHelm = tonumber(args.toragsHelm)
  local initialToragsPlatebody = tonumber(args.toragsPlatebody)
  local initialToragsPlatelegs = tonumber(args.toragsPlatelegs)
  local initialGuthansWarspear = tonumber(args.guthansWarspear)
  local initialGuthansHelm = tonumber(args.guthansHelm)
  local initialGuthansPlatebody = tonumber(args.guthansPlatebody)
  local initialGuthansChainskirt = tonumber(args.guthansChainskirt)
  local initialKarilsPistolCrossbow = tonumber(args.karilsPistolCrossbow)
  local initialKarilsOffHandPistolCrossbow = tonumber(args.karilsOffHandPistolCrossbow)
  local initialKarilsCrossbow = tonumber(args.karilsCrossbow)
  local initialKarilsCoif = tonumber(args.karilsCoif)
  local initialKarilsTop = tonumber(args.karilsTop)
  local initialKarilsSkirt = tonumber(args.karilsSkirt)
  local initialAhrimsWand = tonumber(args.ahrimsWand)
  local initialAhrimsBookOfMagic = tonumber(args.ahrimsBookOfMagic)
  local initialAhrimsStaff = tonumber(args.ahrimsStaff)
  local initialAhrimsHood = tonumber(args.ahrimsHood)
  local initialAhrimsRobeTop = tonumber(args.ahrimsRobeTop)
  local initialAhrimsRobeSkirt = tonumber(args.ahrimsRobeSkirt)
  local initialAkrisaesWarMace = tonumber(args.akrisaesWarMace)
  local initialAkrisaesHood = tonumber(args.akrisaesHood)
  local initialAkrisaesRobeTop = tonumber(args.akrisaesRobeTop)
  local initialAkrisaesRobeSkirt = tonumber(args.akrisaesRobeSkirt)
  local initialLinzasHammer = tonumber(args.linzasHammer)
  local initialLinzasShield = tonumber(args.linzasShield)
  local initialLinzasHelm = tonumber(args.linzasHelm)
  local initialLinzasCuirass = tonumber(args.linzasCuirass)
  local initialLinzasGreaves = tonumber(args.linzasGreaves)
  local initialCorruptionSigil = tonumber(args.corruptionSigil)
  local veracsFlail = initialVeracsFlail--Verac's flail
  local veracsHelm = initialVeracsHelm--Verac's helm
  local veracsBrassard = initialVeracsBrassard--Verac's brassard
  local veracsPlateskirt = initialVeracsPlateskirt--Verac's plateskirt
  local dharoksGreataxe = initialDharoksGreataxe--Dharok's greataxe
  local dharoksHelm = initialDharoksHelm--Dharok's helm
  local dharoksPlatebody = initialDharoksPlatebody--Dharok's platebody
  local dharoksPlatelegs = initialDharoksPlatelegs--Dharok's platelegs
  local toragsHammer = initialToragsHammer--Torag's hammer
  local toragsHelm = initialToragsHelm--Torag's helm
  local toragsPlatebody = initialToragsPlatebody--Torag's platebody
  local toragsPlatelegs = initialToragsPlatelegs--Torag's platelegs
  local guthansWarspear = initialGuthansWarspear--Guthan's warspear
  local guthansHelm = initialGuthansHelm--Guthan's helm
  local guthansPlatebody = initialGuthansPlatebody--Guthan's platebody
  local guthansChainskirt = initialGuthansChainskirt--Guthan's chainskirt
  local karilsPistolCrossbow = initialKarilsPistolCrossbow--Karil's pistol crossbow
  local karilsOffHandPistolCrossbow = initialKarilsOffHandPistolCrossbow--Karil's off-hand pistol crossbow
  local karilsCrossbow = initialKarilsCrossbow--Karil's crossbow
  local karilsCoif = initialKarilsCoif--Karil's coif
  local karilsTop = initialKarilsTop--Karil's top
  local karilsSkirt = initialKarilsSkirt--Karil's skirt
  local ahrimsWand = initialAhrimsWand--Ahrim's wand
  local ahrimsBookOfMagic = initialAhrimsBookOfMagic--Ahrim's book of magic
  local ahrimsStaff = initialAhrimsStaff--Ahrim's staff
  local ahrimsHood = initialAhrimsHood--Ahrim's hood
  local ahrimsRobeTop = initialAhrimsRobeTop--Ahrim's robe top
  local ahrimsRobeSkirt = initialAhrimsRobeSkirt--Ahrim's robe skirt
  local akrisaesWarMace = initialAkrisaesWarMace--Akrisae's war mace
  local akrisaesHood = initialAkrisaesHood--Akrisae's hood
  local akrisaesRobeTop = initialAkrisaesRobeTop--Akrisae's robe top
  local akrisaesRobeSkirt = initialAkrisaesRobeSkirt--Akrisae's robe skirt
  local linzasHammer = initialLinzasHammer--Linza's hammer 1/192
  local linzasShield = initialLinzasShield--Linza's shield 1/192
  local linzasHelm = initialLinzasHelm--Linza's helm 1/192
  local linzasCuirass = initialLinzasCuirass--Linza's cuirass 1/192
  local linzasGreaves = initialLinzasGreaves--Linza's greaves 1/192
  local corruptionSigil = initialCorruptionSigil--Corruption sigil 1/50 to 1/350 from 0 to 7 wights killed
  local wights = {}
  if initialVeracTheDefiled == 1 then
    table.insert(wights, 1)
  end
  if initialDharokTheWretched == 1 then
    table.insert(wights, 2)
  end
  if initialToragTheCorrupted == 1 then
    table.insert(wights, 3)
  end
  if initialGuthanTheInfested == 1 then
    table.insert(wights, 4)
  end
  if initialKarilTheTainted == 1 then
    table.insert(wights, 5)
  end
  if initialAhrimTheBlighted == 1 then
    table.insert(wights, 6)
  end
  if initialAkrisaeTheDoomed == 1 then
    table.insert(wights, 7)
  end
  local wightsCount = table.getn(wights)
  local uniqueTableDropRate = math.max(73, 450 - wightsCount * 58)
  local barrowsTotemDropRate = 20 - wightsCount
  local corruptionSigilDropRate = math.max(50, 50 * (7 - wightsCount))
  math.randomseed(os.time())
  for i=1,kills do
    if initialLinzaTheDisgraced == 1 then
      local uniqueTableRNG = math.random(1, 192)
      if uniqueTableRNG == 1 then
        local linzaTheDisgracedRNG = math.random(1, 5)
        if linzaTheDisgracedRNG == 1 then
          linzasHammer = linzasHammer + 1
        elseif linzaTheDisgracedRNG == 2 then
          linzasShield = linzasShield + 1
        elseif linzaTheDisgracedRNG == 3 then
          linzasHelm = linzasHelm + 1
        elseif linzaTheDisgracedRNG == 4 then
          linzasCuirass = linzasCuirass + 1
        elseif linzaTheDisgracedRNG == 5 then
          linzasGreaves = linzasGreaves + 1
        end
      end
    end
    for i=1,wightsCount do
      local uniqueTableRNG = math.random(1, uniqueTableDropRate)
      if uniqueTableRNG == 1 then
        local wightsRNG = math.random(1, wightsCount)
        if wights[wightsRNG] == 1 then
          local veracTheDefiledRNG = math.random(1, 4)
          if veracTheDefiledRNG == 1 then
            veracsFlail = veracsFlail + 1
          elseif veracTheDefiledRNG == 2 then
            veracsHelm = veracsHelm + 1
          elseif veracTheDefiledRNG == 3 then
            veracsBrassard = veracsBrassard + 1
          elseif veracTheDefiledRNG == 4 then
            veracsPlateskirt = veracsPlateskirt + 1
          end
        elseif wights[wightsRNG] == 2 then
          local dharokTheWretchedRNG = math.random(1, 4)
          if dharokTheWretchedRNG == 1 then
            dharoksGreataxe = dharoksGreataxe + 1
          elseif dharokTheWretchedRNG == 2 then
            dharoksHelm = dharoksHelm + 1
          elseif dharokTheWretchedRNG == 3 then
            dharoksPlatebody = dharoksPlatebody + 1
          elseif dharokTheWretchedRNG == 4 then
            dharoksPlatelegs = dharoksPlatelegs + 1
          end
        elseif wights[wightsRNG] == 3 then
          local toragTheCorruptedRNG = math.random(1, 4)
          if toragTheCorruptedRNG == 1 then
            toragsHammer = toragsHammer + 1
          elseif toragTheCorruptedRNG == 2 then
            toragsHelm = toragsHelm + 1
          elseif toragTheCorruptedRNG == 3 then
            toragsPlatebody = toragsPlatebody + 1
          elseif toragTheCorruptedRNG == 4 then
            toragsPlatelegs = toragsPlatelegs + 1
          end
        elseif wights[wightsRNG] == 4 then
          local guthanTheInfestedRNG = math.random(1, 4)
          if guthanTheInfestedRNG == 1 then
            guthansWarspear = guthansWarspear + 1
          elseif guthanTheInfestedRNG == 2 then
            guthansHelm = guthansHelm + 1
          elseif guthanTheInfestedRNG == 3 then
            guthansPlatebody = guthansPlatebody + 1
          elseif guthanTheInfestedRNG == 4 then
            guthansChainskirt = guthansChainskirt + 1
          end
        elseif wights[wightsRNG] == 5 then
          local karilTheTaintedRNG = math.random(1, 6)
          if karilTheTaintedRNG == 1 then
            karilsPistolCrossbow = karilsPistolCrossbow + 1
          elseif karilTheTaintedRNG == 2 then
            karilsOffHandPistolCrossbow = karilsOffHandPistolCrossbow + 1
          elseif karilTheTaintedRNG == 3 then
            karilsCrossbow = karilsCrossbow + 1
          elseif karilTheTaintedRNG == 4 then
            karilsCoif = karilsCoif + 1
          elseif karilTheTaintedRNG == 5 then
            karilsTop = karilsTop + 1
          elseif karilTheTaintedRNG == 6 then
            karilsSkirt = karilsSkirt + 1
          end
        elseif wights[wightsRNG] == 6 then
          local ahrimTheBlightedRNG = math.random(1, 6)
          if ahrimTheBlightedRNG == 1 then
            ahrimsWand = ahrimsWand + 1
          elseif ahrimTheBlightedRNG == 2 then
            ahrimsBookOfMagic = ahrimsBookOfMagic + 1
          elseif ahrimTheBlightedRNG == 3 then
            ahrimsStaff = ahrimsStaff + 1
          elseif ahrimTheBlightedRNG == 4 then
            ahrimsHood = ahrimsHood + 1
          elseif ahrimTheBlightedRNG == 5 then
            ahrimsRobeTop = ahrimsRobeTop + 1
          elseif ahrimTheBlightedRNG == 6 then
            ahrimsRobeSkirt = ahrimsRobeSkirt + 1
          end
        elseif wights[wightsRNG] == 7 then
          local akrisaeTheDoomedRNG = math.random(1, 4)
          if akrisaeTheDoomedRNG == 1 then
            akrisaesWarMace = akrisaesWarMace + 1
          elseif akrisaeTheDoomedRNG == 2 then
            akrisaesHood = akrisaesHood + 1
          elseif akrisaeTheDoomedRNG == 3 then
            akrisaesRobeTop = akrisaesRobeTop + 1
          elseif akrisaeTheDoomedRNG == 4 then
            akrisaesRobeSkirt = akrisaesRobeSkirt + 1
          end
        end
      elseif math.random(1, barrowsTotemDropRate) == 1 then
        --Barrows totem
      elseif math.random(1, corruptionSigilDropRate) == 1 then
        corruptionSigil = corruptionSigil + 1
      end
    end
    killCount = killCount + 1
    if veracsFlail >= 1 and veracsHelm >= 1 and veracsBrassard >= 1 and veracsPlateskirt >= 1 and dharoksGreataxe >= 1 and dharoksHelm >= 1 and dharoksPlatebody >= 1 and dharoksPlatelegs >= 1 and toragsHammer >= 1 and toragsHelm >= 1 and toragsPlatebody >= 1 and toragsPlatelegs >= 1 and guthansWarspear >= 1 and guthansHelm >= 1 and guthansPlatebody >= 1 and guthansChainskirt >= 1 and karilsPistolCrossbow >= 1 and karilsOffHandPistolCrossbow >= 1 and karilsCrossbow >= 1 and karilsCoif >= 1 and karilsTop >= 1 and karilsSkirt >= 1 and ahrimsWand >= 1 and ahrimsBookOfMagic >= 1 and ahrimsStaff >= 1 and ahrimsHood >= 1 and ahrimsRobeTop >= 1 and ahrimsRobeSkirt >= 1 and akrisaesWarMace >= 1 and akrisaesHood >= 1 and akrisaesRobeTop >= 1 and akrisaesRobeSkirt >= 1 and linzasHammer >= 1 and linzasShield >= 1 and linzasHelm >= 1 and linzasCuirass >= 1 and linzasGreaves >= 1 and corruptionSigil >= 1 then
      killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
      veracsFlail = initialVeracsFlail
      veracsHelm = initialVeracsHelm
      veracsBrassard = initialVeracsBrassard
      veracsPlateskirt = initialVeracsPlateskirt
      dharoksGreataxe = initialDharoksGreataxe
      dharoksHelm = initialDharoksHelm
      dharoksPlatebody = initialDharoksPlatebody
      dharoksPlatelegs = initialDharoksPlatelegs
      toragsHammer = initialToragsHammer
      toragsHelm = initialToragsHelm
      toragsPlatebody = initialToragsPlatebody
      toragsPlatelegs = initialToragsPlatelegs
      guthansWarspear = initialGuthansWarspear
      guthansHelm = initialGuthansHelm
      guthansPlatebody = initialGuthansPlatebody
      guthansChainskirt = initialGuthansChainskirt
      karilsPistolCrossbow = initialKarilsPistolCrossbow
      karilsOffHandPistolCrossbow = initialKarilsOffHandPistolCrossbow
      karilsCrossbow = initialKarilsCrossbow
      karilsCoif = initialKarilsCoif
      karilsTop = initialKarilsTop
      karilsSkirt = initialKarilsSkirt
      ahrimsWand = initialAhrimsWand
      ahrimsBookOfMagic = initialAhrimsBookOfMagic
      ahrimsStaff = initialAhrimsStaff
      ahrimsHood = initialAhrimsHood
      ahrimsRobeTop = initialAhrimsRobeTop
      ahrimsRobeSkirt = initialAhrimsRobeSkirt
      akrisaesWarMace = initialAkrisaesWarMace
      akrisaesHood = initialAkrisaesHood
      akrisaesRobeTop = initialAkrisaesRobeTop
      akrisaesRobeSkirt = initialAkrisaesRobeSkirt
      linzasHammer = initialLinzasHammer
      linzasShield = initialLinzasShield
      linzasHelm = initialLinzasHelm
      linzasCuirass = initialLinzasCuirass
      linzasGreaves = initialLinzasGreaves
      corruptionSigil = initialCorruptionSigil
    end
  end
  local averageKills = kills / completionCount
  return "<p><strong>" .. string.format("%.0f", kills) .. "</strong> Barrows chests were looted on a click of a button!<br>The selected boss collection log was completed in <strong>" .. string.format("%.0f", averageKills) .. "</strong> looted Barrows chest(s) on average, across a sample size of <strong>" .. string.format("%.0f", kills) .. "</strong> looted Barrows chests.<br>The least amount of looted Barrows chest(s) it took to complete the selected boss collection log was <strong>" .. string.format("%.0f", leastKills) .. "</strong> looted Barrows chest(s).<br>The most amount of looted Barrows chest(s) it took to complete the selected boss collection log was <strong>" .. string.format("%.0f", mostKills) .. "</strong> looted Barrows chest(s).</p>"
end

function BarrowsRiseOfTheSix(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialMalevolentEnergy = tonumber(args.malevolentEnergy)
  local initialMalevolentKiteshield = tonumber(args.malevolentKiteshield)
  local initialVengefulKiteshield = tonumber(args.vengefulKiteshield)
  local initialMercilessKiteshield = tonumber(args.mercilessKiteshield)
  local initialVeracTheBobbled = tonumber(args.veracTheBobbled)
  local initialDharokTheBobbled = tonumber(args.dharokTheBobbled)
  local initialToragTheBobbled = tonumber(args.toragTheBobbled)
  local initialGuthanTheBobbled = tonumber(args.guthanTheBobbled)
  local initialKarilTheBobbled = tonumber(args.karilTheBobbled)
  local initialAhrimTheBobbled = tonumber(args.ahrimTheBobbled)
  initialMalevolentEnergy = initialMalevolentEnergy + (initialVeracTheBobbled + initialDharokTheBobbled + initialToragTheBobbled + initialGuthanTheBobbled + initialKarilTheBobbled + initialAhrimTheBobbled) * 250
  local malevolentEnergy = initialMalevolentEnergy--Malevolent energy 1/2 for 1 or 2 Malevolent energies
  local malevolentKiteshield = initialMalevolentKiteshield--Malevolent kiteshield 1/80 then 1/3
  local vengefulKiteshield = initialVengefulKiteshield--Vengeful kiteshield 1/80 then 1/3
  local mercilessKiteshield = initialMercilessKiteshield--Merciless kiteshield 1/80 then 1/3
  local veracTheBobbled = initialVeracTheBobbled--250 Malevolent Energy and Barrows - Verac's set
  local dharokTheBobbled = initialDharokTheBobbled--250 Malevolent Energy and Barrows - Dharok's set
  local toragTheBobbled = initialToragTheBobbled--250 Malevolent Energy and Barrows - Torag's set
  local guthanTheBobbled = initialGuthanTheBobbled--250 Malevolent Energy and Barrows - Guthan's set
  local karilTheBobbled = initialKarilTheBobbled--250 Malevolent Energy and Barrows - Karil's set
  local ahrimTheBobbled = initialAhrimTheBobbled--250 Malevolent Energy and Barrows - Ahrim's set
  math.randomseed(os.time())
  for i=1,kills do
    local malevolentEnergyRNG = math.random(1, 2)
    local uniqueTableRNG = math.random(1, 80)
    if malevolentEnergyRNG == 1 then
      malevolentEnergy = malevolentEnergy + 1
    else
      malevolentEnergy = malevolentEnergy + 2
    end
    if uniqueTableRNG == 1 then
      local malevolentVengefulMercilessKiteshieldRNG = math.random(1, 3)
      if malevolentVengefulMercilessKiteshieldRNG == 1 then
        malevolentKiteshield = malevolentKiteshield + 1
      elseif malevolentVengefulMercilessKiteshieldRNG == 2 then
        vengefulKiteshield = vengefulKiteshield + 1
      elseif malevolentVengefulMercilessKiteshieldRNG == 3 then
        mercilessKiteshield = mercilessKiteshield + 1
      end
    end
    killCount = killCount + 1
    if malevolentEnergy >= 1500 and malevolentKiteshield >= 1 and vengefulKiteshield >= 1 and mercilessKiteshield >= 1 then
      killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
      malevolentEnergy = initialMalevolentEnergy
      malevolentKiteshield = initialMalevolentKiteshield
      vengefulKiteshield = initialVengefulKiteshield
      mercilessKiteshield = initialMercilessKiteshield
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function CommanderZilyana(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialHardMode = tonumber(args.hardModeCommanderZilyana)
  local initialBodyguards = tonumber(args.starlight) + tonumber(args.bree) + tonumber(args.growler)
  local initialSaradominSword = tonumber(args.saradominSword)
  local initialArmadylCrossbow = tonumber(args.armadylCrossbow)
  local initialOffHandArmadylCrossbow = tonumber(args.offHandArmadylCrossbow)
  local initialSaradominsWhisper = tonumber(args.saradominsWhisper)
  local initialSaradominsMurmur = tonumber(args.saradominsMurmur)
  local initialSaradominsHiss = tonumber(args.saradominsHiss)
  local initialGodswordShard1 = tonumber(args.godswordShard1CommanderZilyana)
  local initialGodswordShard2 = tonumber(args.godswordShard2CommanderZilyana)
  local initialGodswordShard3 = tonumber(args.godswordShard3CommanderZilyana)
  local initialSaradominHilt = tonumber(args.saradominHilt)
  local initialZilyanasNotes = tonumber(args.zilyanasNotes)
  local initialWarpriestOfSaradominHelm = tonumber(args.warpriestOfSaradominHelm)
  local initialWarpriestOfSaradominCuirass = tonumber(args.warpriestOfSaradominCuirass)
  local initialWarpriestOfSaradominGreaves = tonumber(args.warpriestOfSaradominGreaves)
  local initialWarpriestOfSaradominGauntlets = tonumber(args.warpriestOfSaradominGauntlets)
  local initialWarpriestOfSaradominBoots = tonumber(args.warpriestOfSaradominBoots)
  local initialWarpriestOfSaradominCape = tonumber(args.warpriestOfSaradominCape)
  local initialAuburnLock = tonumber(args.auburnLock)
  local saradominSword = initialSaradominSword--Saradomin sword 2/128 then 1/5
  local armadylCrossbow = initialArmadylCrossbow--Armadyl crossbow 2/128 then 1/5 then 1/2
  local offHandArmadylCrossbow = initialOffHandArmadylCrossbow--Off-hand Armadyl crossbow 2/128 then 1/5 then 1/2
  local saradominsWhisper = initialSaradominsWhisper--Saradomin's whisper 2/128 then 1/5
  local saradominsMurmur = initialSaradominsMurmur--Saradomin's murmur 2/128 then 1/5
  local saradominsHiss = initialSaradominsHiss--Saradomin's hiss 2/128 then 1/5
  local godswordShard1 = initialGodswordShard1--Godsword shard 1 1/128 then 1/2 then 1/3
  local godswordShard2 = initialGodswordShard2--Godsword shard 2 1/128 then 1/2 then 1/3
  local godswordShard3 = initialGodswordShard3--Godsword shard 3 1/128 then 1/2 then 1/3
  local saradominHilt = initialSaradominHilt--Saradomin hilt 1/128 then 1/4
  local zilyanasNotes = initialZilyanasNotes--Zilyana's Notes 1/1 with each of the seven unique drops
  local warpriestOfSaradominHelm = initialWarpriestOfSaradominHelm--Warpriest of Saradomin helm 1/128 then 1/6
  local warpriestOfSaradominCuirass = initialWarpriestOfSaradominCuirass--Warpriest of Saradomin cuirass 1/128 then 1/6
  local warpriestOfSaradominGreaves = initialWarpriestOfSaradominGreaves--Warpriest of Saradomin greaves 1/128 then 1/6
  local warpriestOfSaradominGauntlets = initialWarpriestOfSaradominGauntlets--Warpriest of Saradomin gauntlets 1/128 then 1/6
  local warpriestOfSaradominBoots = initialWarpriestOfSaradominBoots--Warpriest of Saradomin boots 1/128 then 1/6
  local warpriestOfSaradominCape = initialWarpriestOfSaradominCape--Warpriest of Saradomin cape 1/128 then 1/6
  local auburnLock = initialAuburnLock--Auburn lock 1/5000 or 1/1000 in hard mode with a threshold of 1000
  math.randomseed(os.time())
  if initialHardMode == 1 then
    for i=1,kills do
      local mainTableRNG = math.random(1, 128)
      local warpriestTableRNG = math.random(1, 128)
      if mainTableRNG >= 1 and mainTableRNG <= 2 then
        local uniqueTableRNG = math.random(1, 5)
        if uniqueTableRNG == 1 then
          saradominSword = saradominSword + 1
          zilyanasNotes = zilyanasNotes + 1
        elseif uniqueTableRNG == 2 then
          if math.random(1, 2) == 1 then
            armadylCrossbow = armadylCrossbow + 1
            zilyanasNotes = zilyanasNotes + 1
          else
            offHandArmadylCrossbow = offHandArmadylCrossbow + 1
            zilyanasNotes = zilyanasNotes + 1
          end
        elseif uniqueTableRNG == 3 then
          saradominsWhisper = saradominsWhisper + 1
          zilyanasNotes = zilyanasNotes + 1
        elseif uniqueTableRNG == 4 then
          saradominsMurmur = saradominsMurmur + 1
          zilyanasNotes = zilyanasNotes + 1
        elseif uniqueTableRNG == 5 then
          saradominsHiss = saradominsHiss + 1
          zilyanasNotes = zilyanasNotes + 1
        end
      elseif mainTableRNG == 3 then
        if math.random(1, 2) == 1 then
          local godswordShardRNG = math.random(1, 3)
          if godswordShardRNG == 1 then
            godswordShard1 = godswordShard1 + 1
          elseif godswordShardRNG == 2 then
            godswordShard2 = godswordShard2 + 1
          elseif godswordShardRNG == 3 then
            godswordShard3 = godswordShard3 + 1
          end
        end
      elseif mainTableRNG == 4 then
        if math.random(1, 4) == 1 then
          saradominHilt = saradominHilt + 1
          zilyanasNotes = zilyanasNotes + 1
        end
      end
      if warpriestTableRNG == 1 then
        local warpriestRNG = math.random(1, 6)
        if warpriestRNG == 1 then
          warpriestOfSaradominHelm = warpriestOfSaradominHelm + 1
        elseif warpriestRNG == 2 then
          warpriestOfSaradominCuirass = warpriestOfSaradominCuirass + 1
        elseif warpriestRNG == 3 then
          warpriestOfSaradominGreaves = warpriestOfSaradominGreaves + 1
        elseif warpriestRNG == 4 then
          warpriestOfSaradominGauntlets = warpriestOfSaradominGauntlets + 1
        elseif warpriestRNG == 5 then
          warpriestOfSaradominBoots = warpriestOfSaradominBoots + 1
        elseif warpriestRNG == 6 then
          warpriestOfSaradominCape = warpriestOfSaradominCape + 1
        end
      end
      auburnLock = auburnLock + petRNG(1000, 1000, killCount)
      for i=1, initialBodyguards do
        local mainTableRNG = math.random(1, 128)
        local warpriestTableRNG = math.random(1, 128)
        if mainTableRNG == 1 then
          local uniqueTableRNG = math.random(1, 320)
          if uniqueTableRNG == 1 then
            saradominSword = saradominSword + 1
            zilyanasNotes = zilyanasNotes + 1
          elseif uniqueTableRNG == 2 then
            if math.random(1, 2) == 1 then
              armadylCrossbow = armadylCrossbow + 1
              zilyanasNotes = zilyanasNotes + 1
            else
              offHandArmadylCrossbow = offHandArmadylCrossbow + 1
              zilyanasNotes = zilyanasNotes + 1
            end
          elseif uniqueTableRNG == 3 then
            saradominsWhisper = saradominsWhisper + 1
            zilyanasNotes = zilyanasNotes + 1
          elseif uniqueTableRNG == 4 then
            saradominsMurmur = saradominsMurmur + 1
            zilyanasNotes = zilyanasNotes + 1
          elseif uniqueTableRNG == 5 then
            saradominsHiss = saradominsHiss + 1
            zilyanasNotes = zilyanasNotes + 1
          end
        elseif mainTableRNG == 2 then
          if math.random(1, 4) == 1 then
            local godswordShardRNG = math.random(1, 3)
            if godswordShardRNG == 1 then
              godswordShard1 = godswordShard1 + 1
            elseif godswordShardRNG == 2 then
              godswordShard2 = godswordShard2 + 1
            elseif godswordShardRNG == 3 then
              godswordShard3 = godswordShard3 + 1
            end
          end
        end
        if warpriestTableRNG == 1 then
          local warpriestRNG = math.random(1, 6)
          if warpriestRNG == 1 then
            warpriestOfSaradominHelm = warpriestOfSaradominHelm + 1
          elseif warpriestRNG == 2 then
            warpriestOfSaradominCuirass = warpriestOfSaradominCuirass + 1
          elseif warpriestRNG == 3 then
            warpriestOfSaradominGreaves = warpriestOfSaradominGreaves + 1
          elseif warpriestRNG == 4 then
            warpriestOfSaradominGauntlets = warpriestOfSaradominGauntlets + 1
          elseif warpriestRNG == 5 then
            warpriestOfSaradominBoots = warpriestOfSaradominBoots + 1
          elseif warpriestRNG == 6 then
            warpriestOfSaradominCape = warpriestOfSaradominCape + 1
          end
        end
      end
      killCount = killCount + 1
      if saradominSword >= 1 and armadylCrossbow >= 1 and offHandArmadylCrossbow >= 1 and saradominsWhisper >= 1 and saradominsMurmur >= 1 and saradominsHiss >= 1 and godswordShard1 >= 1 and godswordShard2 >= 1 and godswordShard3 >= 1 and saradominHilt >= 1 and zilyanasNotes >= 1 and warpriestOfSaradominHelm >= 1 and warpriestOfSaradominCuirass >= 1 and warpriestOfSaradominGreaves >= 1 and warpriestOfSaradominGauntlets >= 1 and warpriestOfSaradominBoots >= 1 and warpriestOfSaradominCape >= 1 and auburnLock >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        saradominSword = initialSaradominSword
        armadylCrossbow = initialArmadylCrossbow
        offHandArmadylCrossbow = initialOffHandArmadylCrossbow
        saradominsWhisper = initialSaradominsWhisper
        saradominsMurmur = initialSaradominsMurmur
        saradominsHiss = initialSaradominsHiss
        godswordShard1 = initialGodswordShard1
        godswordShard2 = initialGodswordShard2
        godswordShard3 = initialGodswordShard3
        saradominHilt = initialSaradominHilt
        zilyanasNotes = initialZilyanasNotes
        warpriestOfSaradominHelm = initialWarpriestOfSaradominHelm
        warpriestOfSaradominCuirass = initialWarpriestOfSaradominCuirass
        warpriestOfSaradominGreaves = initialWarpriestOfSaradominGreaves
        warpriestOfSaradominGauntlets = initialWarpriestOfSaradominGauntlets
        warpriestOfSaradominBoots = initialWarpriestOfSaradominBoots
        warpriestOfSaradominCape = initialWarpriestOfSaradominCape
        auburnLock = initialAuburnLock
      end
    end
  else
    for i=1,kills do
      local mainTableRNG = math.random(1, 128)
      local warpriestTableRNG = math.random(1, 128)
      if mainTableRNG >= 1 and mainTableRNG <= 2 then
        local uniqueTableRNG = math.random(1, 5)
        if uniqueTableRNG == 1 then
          saradominSword = saradominSword + 1
          zilyanasNotes = zilyanasNotes + 1
        elseif uniqueTableRNG == 2 then
          if math.random(1, 2) == 1 then
            armadylCrossbow = armadylCrossbow + 1
            zilyanasNotes = zilyanasNotes + 1
          else
            offHandArmadylCrossbow = offHandArmadylCrossbow + 1
            zilyanasNotes = zilyanasNotes + 1
          end
        elseif uniqueTableRNG == 3 then
          saradominsWhisper = saradominsWhisper + 1
          zilyanasNotes = zilyanasNotes + 1
        elseif uniqueTableRNG == 4 then
          saradominsMurmur = saradominsMurmur + 1
          zilyanasNotes = zilyanasNotes + 1
        elseif uniqueTableRNG == 5 then
          saradominsHiss = saradominsHiss + 1
          zilyanasNotes = zilyanasNotes + 1
        end
      elseif mainTableRNG == 3 then
        if math.random(1, 2) == 1 then
          local godswordShardRNG = math.random(1, 3)
          if godswordShardRNG == 1 then
            godswordShard1 = godswordShard1 + 1
          elseif godswordShardRNG == 2 then
            godswordShard2 = godswordShard2 + 1
          elseif godswordShardRNG == 3 then
            godswordShard3 = godswordShard3 + 1
          end
        end
      elseif mainTableRNG == 4 then
        if math.random(1, 4) == 1 then
          saradominHilt = saradominHilt + 1
          zilyanasNotes = zilyanasNotes + 1
        end
      end
      if warpriestTableRNG == 1 then
        local warpriestRNG = math.random(1, 6)
        if warpriestRNG == 1 then
          warpriestOfSaradominHelm = warpriestOfSaradominHelm + 1
        elseif warpriestRNG == 2 then
          warpriestOfSaradominCuirass = warpriestOfSaradominCuirass + 1
        elseif warpriestRNG == 3 then
          warpriestOfSaradominGreaves = warpriestOfSaradominGreaves + 1
        elseif warpriestRNG == 4 then
          warpriestOfSaradominGauntlets = warpriestOfSaradominGauntlets + 1
        elseif warpriestRNG == 5 then
          warpriestOfSaradominBoots = warpriestOfSaradominBoots + 1
        elseif warpriestRNG == 6 then
          warpriestOfSaradominCape = warpriestOfSaradominCape + 1
        end
      end
      auburnLock = auburnLock + petRNG(5000, 1000, killCount)
      for i=1, initialBodyguards do
        local mainTableRNG = math.random(1, 128)
        local warpriestTableRNG = math.random(1, 128)
        if mainTableRNG == 1 then
          local uniqueTableRNG = math.random(1, 320)
          if uniqueTableRNG == 1 then
            saradominSword = saradominSword + 1
            zilyanasNotes = zilyanasNotes + 1
          elseif uniqueTableRNG == 2 then
            if math.random(1, 2) == 1 then
              armadylCrossbow = armadylCrossbow + 1
              zilyanasNotes = zilyanasNotes + 1
            else
              offHandArmadylCrossbow = offHandArmadylCrossbow + 1
              zilyanasNotes = zilyanasNotes + 1
            end
          elseif uniqueTableRNG == 3 then
            saradominsWhisper = saradominsWhisper + 1
            zilyanasNotes = zilyanasNotes + 1
          elseif uniqueTableRNG == 4 then
            saradominsMurmur = saradominsMurmur + 1
            zilyanasNotes = zilyanasNotes + 1
          elseif uniqueTableRNG == 5 then
            saradominsHiss = saradominsHiss + 1
            zilyanasNotes = zilyanasNotes + 1
          end
        elseif mainTableRNG == 2 then
          if math.random(1, 4) == 1 then
            local godswordShardRNG = math.random(1, 3)
            if godswordShardRNG == 1 then
              godswordShard1 = godswordShard1 + 1
            elseif godswordShardRNG == 2 then
              godswordShard2 = godswordShard2 + 1
            elseif godswordShardRNG == 3 then
              godswordShard3 = godswordShard3 + 1
            end
          end
        end
        if warpriestTableRNG == 1 then
          local warpriestRNG = math.random(1, 6)
          if warpriestRNG == 1 then
            warpriestOfSaradominHelm = warpriestOfSaradominHelm + 1
          elseif warpriestRNG == 2 then
            warpriestOfSaradominCuirass = warpriestOfSaradominCuirass + 1
          elseif warpriestRNG == 3 then
            warpriestOfSaradominGreaves = warpriestOfSaradominGreaves + 1
          elseif warpriestRNG == 4 then
            warpriestOfSaradominGauntlets = warpriestOfSaradominGauntlets + 1
          elseif warpriestRNG == 5 then
            warpriestOfSaradominBoots = warpriestOfSaradominBoots + 1
          elseif warpriestRNG == 6 then
            warpriestOfSaradominCape = warpriestOfSaradominCape + 1
          end
        end
      end
      killCount = killCount + 1
      if saradominSword >= 1 and armadylCrossbow >= 1 and offHandArmadylCrossbow >= 1 and saradominsWhisper >= 1 and saradominsMurmur >= 1 and saradominsHiss >= 1 and godswordShard1 >= 1 and godswordShard2 >= 1 and godswordShard3 >= 1 and saradominHilt >= 1 and zilyanasNotes >= 1 and warpriestOfSaradominHelm >= 1 and warpriestOfSaradominCuirass >= 1 and warpriestOfSaradominGreaves >= 1 and warpriestOfSaradominGauntlets >= 1 and warpriestOfSaradominBoots >= 1 and warpriestOfSaradominCape >= 1 and auburnLock >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        saradominSword = initialSaradominSword
        armadylCrossbow = initialArmadylCrossbow
        offHandArmadylCrossbow = initialOffHandArmadylCrossbow
        saradominsWhisper = initialSaradominsWhisper
        saradominsMurmur = initialSaradominsMurmur
        saradominsHiss = initialSaradominsHiss
        godswordShard1 = initialGodswordShard1
        godswordShard2 = initialGodswordShard2
        godswordShard3 = initialGodswordShard3
        saradominHilt = initialSaradominHilt
        zilyanasNotes = initialZilyanasNotes
        warpriestOfSaradominHelm = initialWarpriestOfSaradominHelm
        warpriestOfSaradominCuirass = initialWarpriestOfSaradominCuirass
        warpriestOfSaradominGreaves = initialWarpriestOfSaradominGreaves
        warpriestOfSaradominGauntlets = initialWarpriestOfSaradominGauntlets
        warpriestOfSaradominBoots = initialWarpriestOfSaradominBoots
        warpriestOfSaradominCape = initialWarpriestOfSaradominCape
        auburnLock = initialAuburnLock
      end
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function CorporealBeast(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialSpiritShield = tonumber(args.spiritShield)
  local initialHolyElixir = tonumber(args.holyElixir)
  local initialSpectralSigil = tonumber(args.spectralSigil)
  local initialArcaneSigil = tonumber(args.arcaneSigil)
  local initialElysianSigil = tonumber(args.elysianSigil)
  local initialDivineSigil = tonumber(args.divineSigil)
  local initialCorporealBone = tonumber(args.corporealBone)
  local spiritShield = initialSpiritShield--Spirit shield 8/512
  local holyElixir = initialHolyElixir--Holy elixir 3/512
  local spectralSigil = initialSpectralSigil--Spectral sigil 1/512 then 2/5
  local arcaneSigil = initialArcaneSigil--Arcane sigil 1/512 then 1/5
  local elysianSigil = initialElysianSigil--Elysian sigil 1/512 then 1/5
  local divineSigil = initialDivineSigil--Divine sigil 1/512 then 1/5
  local corporealBone = initialCorporealBone--Corporeal bone 1/2500 with a threshold of 500
  math.randomseed(os.time())
  for i=1,kills do
    local mainTableRNG = math.random(1, 512)
    if mainTableRNG == 1 then
      local sigilTableRNG = math.random(1, 5)
      if sigilTableRNG == 1 then
        divineSigil = divineSigil + 1
      elseif sigilTableRNG == 2 then
        elysianSigil = elysianSigil + 1
      elseif sigilTableRNG == 3 then
        arcaneSigil = arcaneSigil + 1
      elseif sigilTableRNG >= 4 and sigilTableRNG <= 5 then
        spectralSigil = spectralSigil + 1
      end
    elseif mainTableRNG >= 2 and mainTableRNG <= 4 then
      holyElixir = holyElixir + 1
    elseif mainTableRNG >= 5 and mainTableRNG <= 12 then
      spiritShield = spiritShield + 1
    end
    corporealBone = corporealBone + petRNG(2500, 500, killCount)
    killCount = killCount + 1
    if spiritShield >=1 and holyElixir >= 1 and spectralSigil >= 1 and arcaneSigil >= 1 and elysianSigil >= 1 and divineSigil >= 1 and corporealBone >= 1 then
      killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
      spiritShield = initialSpiritShield
      holyElixir = initialHolyElixir
      spectralSigil = initialSpectralSigil
      arcaneSigil = initialArcaneSigil
      elysianSigil = initialElysianSigil
      divineSigil = initialDivineSigil
      corporealBone = initialCorporealBone
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function DagannothKings(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialDragonHatchet = tonumber(args.dragonHatchet)
  local initialBerserkerRing = tonumber(args.berserkerRing)
  local initialWarriorRing = tonumber(args.warriorRing)
  local initialSeercull = tonumber(args.seercull)
  local initialArchersRing = tonumber(args.archersRing)
  local initialMudBattlestaff = tonumber(args.mudBattlestaff)
  local initialSeersRing = tonumber(args.seersRing)
  local initialShrivelledDagannothClaw = tonumber(args.shrivelledDagannothClaw)
  local initialDagannothScale = tonumber(args.dagannothScale)
  local initialDagannothEgg = tonumber(args.dagannothEgg)
  local dragonHatchet = initialDragonHatchet--Dragon hatchet 1/128
  local berserkerRing = initialBerserkerRing--Berserker ring 1/128
  local warriorRing = initialWarriorRing--Warrior ring 1/128
  local seercull = initialSeercull--Seercull 1/128
  local archersRing = initialArchersRing--Archers' ring 1/128
  local mudBattlestaff = initialMudBattlestaff--Mud battlestaff 1/128
  local seersRing = initialSeersRing--Seers' ring 1/128
  local shrivelledDagannothClaw = initialShrivelledDagannothClaw--Shrivelled dagannoth claw 1/2500 with a threshold of 1500
  local dagannothScale = initialDagannothScale--Dagannoth scale 1/2500 with a threshold of 1500
  local dagannothEgg = initialDagannothEgg--Dagannoth egg 1/2500 with a threshold of 1500
  math.randomseed(os.time())
  for i=1,kills do
    if dragonHatchet == 0 or berserkerRing == 0 or warriorRing == 0 or shrivelledDagannothClaw == 0 then
      local mainTableRNG = math.random(1, 128)
      if mainTableRNG == 1 then
        dragonHatchet = dragonHatchet + 1
      elseif mainTableRNG == 2 then
        berserkerRing = berserkerRing + 1
      elseif mainTableRNG == 3 then
        warriorRing = warriorRing + 1
      end
      shrivelledDagannothClaw = shrivelledDagannothClaw + petRNG(2500, 1500, killCount)
    elseif dragonHatchet == 0 or seercull == 0 or archersRing == 0 or dagannothScale == 0 then
      local mainTableRNG = math.random(1, 128)
      if mainTableRNG == 1 then
        dragonHatchet = dragonHatchet + 1
      elseif mainTableRNG == 2 then
        seercull = seercull + 1
      elseif mainTableRNG == 3 then
        archersRing = archersRing + 1
      end
      dagannothScale = dagannothScale + petRNG(2500, 1500, killCount)
    elseif dragonHatchet == 0 or mudBattlestaff == 0 or seersRing == 0 or dagannothEgg == 0 then
      local mainTableRNG = math.random(1, 128)
      if mainTableRNG == 1 then
        dragonHatchet = dragonHatchet + 1
      elseif mainTableRNG == 2 then
        mudBattlestaff = mudBattlestaff + 1
      elseif mainTableRNG == 3 then
        seersRing = seersRing + 1
      end
      dagannothEgg = dagannothEgg + petRNG(2500, 1500, killCount)
    end
    killCount = killCount + 1
    if dragonHatchet >= 1 and berserkerRing >= 1 and warriorRing >= 1 and seercull >= 1 and archersRing >= 1 and mudBattlestaff >= 1 and seersRing >= 1 and shrivelledDagannothClaw >= 1 and dagannothScale >= 1 and dagannothEgg >= 1 then
      killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
      dragonHatchet = initialDragonHatchet
      berserkerRing = initialBerserkerRing
      warriorRing = initialWarriorRing
      seercull = initialSeercull
      archersRing = initialArchersRing
      mudBattlestaff = initialMudBattlestaff
      seersRing = initialSeersRing
      shrivelledDagannothClaw = initialShrivelledDagannothClaw
      dagannothScale = initialDagannothScale
      dagannothEgg = initialDagannothEgg
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function GeneralGraardor(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialHardMode = tonumber(args.hardModeGeneralGraardor)
  local initialBodyguards = tonumber(args.sergeantStrongstack) + tonumber(args.sergeantGrimspike) + tonumber(args.sergeantSteelwill)
  local initialBandosWarshield = tonumber(args.bandosWarshield)
  local initialBandosHelmet = tonumber(args.bandosHelmet)
  local initialBandosChestplate = tonumber(args.bandosChestplate)
  local initialBandosTassets = tonumber(args.bandosTassets)
  local initialBandosGloves = tonumber(args.bandosGloves)
  local initialBandosBoots = tonumber(args.bandosBoots)
  local initialGodswordShard1 = tonumber(args.godswordShard1GeneralGraardor)
  local initialGodswordShard2 = tonumber(args.godswordShard2GeneralGraardor)
  local initialGodswordShard3 = tonumber(args.godswordShard3GeneralGraardor)
  local initialBandosHilt = tonumber(args.bandosHilt)
  local initialTheGloryOfGeneralGraardor = tonumber(args.theGloryOfGeneralGraardor)
  local initialWarpriestOfBandosHelm = tonumber(args.warpriestOfBandosHelm)
  local initialWarpriestOfBandosCuirass = tonumber(args.warpriestOfBandosCuirass)
  local initialWarpriestOfBandosGreaves = tonumber(args.warpriestOfBandosGreaves)
  local initialWarpriestOfBandosGauntlets = tonumber(args.warpriestOfBandosGauntlets)
  local initialWarpriestOfBandosBoots = tonumber(args.warpriestOfBandosBoots)
  local initialWarpriestOfBandosCape = tonumber(args.warpriestOfBandosCape)
  local initialDecayingTooth = tonumber(args.decayingTooth)
  local bandosWarshield = initialBandosWarshield--Bandos warshield 2/128 then 1/6
  local bandosHelmet = initialBandosHelmet--Bandos helmet 2/128 then 1/6
  local bandosChestplate = initialBandosChestplate--Bandos chestplate 2/128 then 1/6
  local bandosTassets = initialBandosTassets--Bandos tassets 2/128 then 1/6
  local bandosGloves = initialBandosGloves--Bandos gloves 2/128 then 1/6
  local bandosBoots = initialBandosBoots--Bandos boots 2/128 then 1/6
  local godswordShard1 = initialGodswordShard1--Godsword shard 1 1/128 then 1/2 then 1/3
  local godswordShard2 = initialGodswordShard2--Godsword shard 2 1/128 then 1/2 then 1/3
  local godswordShard3 = initialGodswordShard3--Godsword shard 3 1/128 then 1/2 then 1/3
  local bandosHilt = initialBandosHilt--Bandos hilt 1/128 then 1/4
  local theGloryOfGeneralGraardor = initialTheGloryOfGeneralGraardor--The Glory of General Graardor 1/1 with each of the seven unique drops
  local warpriestOfBandosHelm = initialWarpriestOfBandosHelm--Warpriest of Bandos helm 1/128 then 1/6
  local warpriestOfBandosCuirass = initialWarpriestOfBandosCuirass--Warpriest of Bandos cuirass 1/128 then 1/6
  local warpriestOfBandosGreaves = initialWarpriestOfBandosGreaves--Warpriest of Bandos greaves 1/128 then 1/6
  local warpriestOfBandosGauntlets = initialWarpriestOfBandosGauntlets--Warpriest of Bandos gauntlets 1/128 then 1/6
  local warpriestOfBandosBoots = initialWarpriestOfBandosBoots--Warpriest of Bandos boots 1/128 then 1/6
  local warpriestOfBandosCape = initialWarpriestOfBandosCape--Warpriest of Bandos cape 1/128 then 1/6
  local decayingTooth = initialDecayingTooth--Decaying tooth 1/5000 or 1/1000 in hard mode with a threshold of 1000
  math.randomseed(os.time())
  if initialHardMode == 1 then
    for i=1,kills do
      local mainTableRNG = math.random(1, 128)
      local warpriestTableRNG = math.random(1, 128)
      if mainTableRNG >= 1 and mainTableRNG <= 2 then
        local uniqueTableRNG = math.random(1, 6)
        if uniqueTableRNG == 1 then
          bandosWarshield = bandosWarshield + 1
          theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
        elseif uniqueTableRNG == 2 then
          bandosHelmet = bandosHelmet + 1
          theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
        elseif uniqueTableRNG == 3 then
          bandosChestplate = bandosChestplate + 1
          theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
        elseif uniqueTableRNG == 4 then
          bandosTassets = bandosTassets + 1
          theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
        elseif uniqueTableRNG == 5 then
          bandosGloves = bandosGloves + 1
          theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
        elseif uniqueTableRNG == 6 then
          bandosBoots = bandosBoots + 1
          theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
        end
      elseif mainTableRNG == 3 then
        if math.random(1, 2) == 1 then
          local godswordShardRNG = math.random(1, 3)
          if godswordShardRNG == 1 then
            godswordShard1 = godswordShard1 + 1
          elseif godswordShardRNG == 2 then
            godswordShard2 = godswordShard2 + 1
          elseif godswordShardRNG == 3 then
            godswordShard3 = godswordShard3 + 1
          end
        end
      elseif mainTableRNG == 4 then
        if math.random(1, 4) == 1 then
          bandosHilt = bandosHilt + 1
          theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
        end
      end
      if warpriestTableRNG == 1 then
        local warpriestRNG = math.random(1, 6)
        if warpriestRNG == 1 then
          warpriestOfBandosHelm = warpriestOfBandosHelm + 1
        elseif warpriestRNG == 2 then
          warpriestOfBandosCuirass = warpriestOfBandosCuirass + 1
        elseif warpriestRNG == 3 then
          warpriestOfBandosGreaves = warpriestOfBandosGreaves + 1
        elseif warpriestRNG == 4 then
          warpriestOfBandosGauntlets = warpriestOfBandosGauntlets + 1
        elseif warpriestRNG == 5 then
          warpriestOfBandosBoots = warpriestOfBandosBoots + 1
        elseif warpriestRNG == 6 then
          warpriestOfBandosCape = warpriestOfBandosCape + 1
        end
      end
      decayingTooth = decayingTooth + petRNG(1000, 1000, killCount)
      for i=1, initialBodyguards do
        local mainTableRNG = math.random(1, 128)
        local warpriestTableRNG = math.random(1, 128)
        if mainTableRNG == 1 then
          local uniqueTableRNG = math.random(1, 384)
          if uniqueTableRNG == 1 then
            bandosWarshield = bandosWarshield + 1
            theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
          elseif uniqueTableRNG == 2 then
            bandosHelmet = bandosHelmet + 1
            theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
          elseif uniqueTableRNG == 3 then
            bandosChestplate = bandosChestplate + 1
            theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
          elseif uniqueTableRNG == 4 then
            bandosTassets = bandosTassets + 1
            theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
          elseif uniqueTableRNG == 5 then
            bandosGloves = bandosGloves + 1
            theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
          elseif uniqueTableRNG == 6 then
            bandosBoots = bandosBoots + 1
            theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
          end
        elseif mainTableRNG == 2 then
          if math.random(1, 4) == 1 then
            local godswordShardRNG = math.random(1, 3)
            if godswordShardRNG == 1 then
              godswordShard1 = godswordShard1 + 1
            elseif godswordShardRNG == 2 then
              godswordShard2 = godswordShard2 + 1
            elseif godswordShardRNG == 3 then
              godswordShard3 = godswordShard3 + 1
            end
          end
        end
        if warpriestTableRNG == 1 then
          local warpriestRNG = math.random(1, 6)
          if warpriestRNG == 1 then
            warpriestOfBandosHelm = warpriestOfBandosHelm + 1
          elseif warpriestRNG == 2 then
            warpriestOfBandosCuirass = warpriestOfBandosCuirass + 1
          elseif warpriestRNG == 3 then
            warpriestOfBandosGreaves = warpriestOfBandosGreaves + 1
          elseif warpriestRNG == 4 then
            warpriestOfBandosGauntlets = warpriestOfBandosGauntlets + 1
          elseif warpriestRNG == 5 then
            warpriestOfBandosBoots = warpriestOfBandosBoots + 1
          elseif warpriestRNG == 6 then
            warpriestOfBandosCape = warpriestOfBandosCape + 1
          end
        end
      end
      killCount = killCount + 1
      if bandosWarshield >= 1 and bandosHelmet >= 1 and bandosChestplate >= 1 and bandosTassets >= 1 and bandosGloves >= 1 and bandosBoots >= 1 and godswordShard1 >= 1 and godswordShard2 >= 1 and godswordShard3 >= 1 and bandosHilt >= 1 and theGloryOfGeneralGraardor >= 1 and warpriestOfBandosHelm >= 1 and warpriestOfBandosCuirass >= 1 and warpriestOfBandosGreaves >= 1 and warpriestOfBandosGauntlets >= 1 and warpriestOfBandosBoots >= 1 and warpriestOfBandosCape >= 1 and decayingTooth >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        bandosWarshield = initialBandosWarshield
        bandosHelmet = initialBandosHelmet
        bandosChestplate = initialBandosChestplate
        bandosTassets = initialBandosTassets
        bandosGloves = initialBandosGloves
        bandosBoots = initialBandosBoots
        godswordShard1 = initialGodswordShard1
        godswordShard2 = initialGodswordShard2
        godswordShard3 = initialGodswordShard3
        bandosHilt = initialBandosHilt
        theGloryOfGeneralGraardor = initialTheGloryOfGeneralGraardor
        warpriestOfBandosHelm = initialWarpriestOfBandosHelm
        warpriestOfBandosCuirass = initialWarpriestOfBandosCuirass
        warpriestOfBandosGreaves = initialWarpriestOfBandosGreaves
        warpriestOfBandosGauntlets = initialWarpriestOfBandosGauntlets
        warpriestOfBandosBoots = initialWarpriestOfBandosBoots
        warpriestOfBandosCape = initialWarpriestOfBandosCape
        decayingTooth = initialDecayingTooth
      end
    end
  else
    for i=1,kills do
      local mainTableRNG = math.random(1, 128)
      local warpriestTableRNG = math.random(1, 128)
      if mainTableRNG >= 1 and mainTableRNG <= 2 then
        local uniqueTableRNG = math.random(1, 6)
        if uniqueTableRNG == 1 then
          bandosWarshield = bandosWarshield + 1
          theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
        elseif uniqueTableRNG == 2 then
          bandosHelmet = bandosHelmet + 1
          theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
        elseif uniqueTableRNG == 3 then
          bandosChestplate = bandosChestplate + 1
          theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
        elseif uniqueTableRNG == 4 then
          bandosTassets = bandosTassets + 1
          theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
        elseif uniqueTableRNG == 5 then
          bandosGloves = bandosGloves + 1
          theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
        elseif uniqueTableRNG == 6 then
          bandosBoots = bandosBoots + 1
          theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
        end
      elseif mainTableRNG == 3 then
        if math.random(1, 2) == 1 then
          local godswordShardRNG = math.random(1, 3)
          if godswordShardRNG == 1 then
            godswordShard1 = godswordShard1 + 1
          elseif godswordShardRNG == 2 then
            godswordShard2 = godswordShard2 + 1
          elseif godswordShardRNG == 3 then
            godswordShard3 = godswordShard3 + 1
          end
        end
      elseif mainTableRNG == 4 then
        if math.random(1, 4) == 1 then
          bandosHilt = bandosHilt + 1
          theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
        end
      end
      if warpriestTableRNG == 1 then
        local warpriestRNG = math.random(1, 6)
        if warpriestRNG == 1 then
          warpriestOfBandosHelm = warpriestOfBandosHelm + 1
        elseif warpriestRNG == 2 then
          warpriestOfBandosCuirass = warpriestOfBandosCuirass + 1
        elseif warpriestRNG == 3 then
          warpriestOfBandosGreaves = warpriestOfBandosGreaves + 1
        elseif warpriestRNG == 4 then
          warpriestOfBandosGauntlets = warpriestOfBandosGauntlets + 1
        elseif warpriestRNG == 5 then
          warpriestOfBandosBoots = warpriestOfBandosBoots + 1
        elseif warpriestRNG == 6 then
          warpriestOfBandosCape = warpriestOfBandosCape + 1
        end
      end
      decayingTooth = decayingTooth + petRNG(5000, 1000, killCount)
      for i=1, initialBodyguards do
        local mainTableRNG = math.random(1, 128)
        local warpriestTableRNG = math.random(1, 128)
        if mainTableRNG == 1 then
          local uniqueTableRNG = math.random(1, 384)
          if uniqueTableRNG == 1 then
            bandosWarshield = bandosWarshield + 1
            theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
          elseif uniqueTableRNG == 2 then
            bandosHelmet = bandosHelmet + 1
            theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
          elseif uniqueTableRNG == 3 then
            bandosChestplate = bandosChestplate + 1
            theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
          elseif uniqueTableRNG == 4 then
            bandosTassets = bandosTassets + 1
            theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
          elseif uniqueTableRNG == 5 then
            bandosGloves = bandosGloves + 1
            theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
          elseif uniqueTableRNG == 6 then
            bandosBoots = bandosBoots + 1
            theGloryOfGeneralGraardor = theGloryOfGeneralGraardor + 1
          end
        elseif mainTableRNG == 2 then
          if math.random(1, 4) == 1 then
            local godswordShardRNG = math.random(1, 3)
            if godswordShardRNG == 1 then
              godswordShard1 = godswordShard1 + 1
            elseif godswordShardRNG == 2 then
              godswordShard2 = godswordShard2 + 1
            elseif godswordShardRNG == 3 then
              godswordShard3 = godswordShard3 + 1
            end
          end
        end
        if warpriestTableRNG == 1 then
          local warpriestRNG = math.random(1, 6)
          if warpriestRNG == 1 then
            warpriestOfBandosHelm = warpriestOfBandosHelm + 1
          elseif warpriestRNG == 2 then
            warpriestOfBandosCuirass = warpriestOfBandosCuirass + 1
          elseif warpriestRNG == 3 then
            warpriestOfBandosGreaves = warpriestOfBandosGreaves + 1
          elseif warpriestRNG == 4 then
            warpriestOfBandosGauntlets = warpriestOfBandosGauntlets + 1
          elseif warpriestRNG == 5 then
            warpriestOfBandosBoots = warpriestOfBandosBoots + 1
          elseif warpriestRNG == 6 then
            warpriestOfBandosCape = warpriestOfBandosCape + 1
          end
        end
      end
      killCount = killCount + 1
      if bandosWarshield >= 1 and bandosHelmet >= 1 and bandosChestplate >= 1 and bandosTassets >= 1 and bandosGloves >= 1 and bandosBoots >= 1 and godswordShard1 >= 1 and godswordShard2 >= 1 and godswordShard3 >= 1 and bandosHilt >= 1 and theGloryOfGeneralGraardor >= 1 and warpriestOfBandosHelm >= 1 and warpriestOfBandosCuirass >= 1 and warpriestOfBandosGreaves >= 1 and warpriestOfBandosGauntlets >= 1 and warpriestOfBandosBoots >= 1 and warpriestOfBandosCape >= 1 and decayingTooth >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        bandosWarshield = initialBandosWarshield
        bandosHelmet = initialBandosHelmet
        bandosChestplate = initialBandosChestplate
        bandosTassets = initialBandosTassets
        bandosGloves = initialBandosGloves
        bandosBoots = initialBandosBoots
        godswordShard1 = initialGodswordShard1
        godswordShard2 = initialGodswordShard2
        godswordShard3 = initialGodswordShard3
        bandosHilt = initialBandosHilt
        theGloryOfGeneralGraardor = initialTheGloryOfGeneralGraardor
        warpriestOfBandosHelm = initialWarpriestOfBandosHelm
        warpriestOfBandosCuirass = initialWarpriestOfBandosCuirass
        warpriestOfBandosGreaves = initialWarpriestOfBandosGreaves
        warpriestOfBandosGauntlets = initialWarpriestOfBandosGauntlets
        warpriestOfBandosBoots = initialWarpriestOfBandosBoots
        warpriestOfBandosCape = initialWarpriestOfBandosCape
        decayingTooth = initialDecayingTooth
      end
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function GiantMole(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialHardMode = tonumber(args.hardModeGiantMole)
  local initialClingyMole = tonumber(args.clingyMole)
  local initialDragon2hSword = tonumber(args.dragon2hSwordGiantMole)
  local initialRottenFang = tonumber(args.rottenFang)
  local clingyMole = initialClingyMole--Clingy mole 5/52 or 10/52 in hard mode
  local dragon2hSword = initialDragon2hSword--Dragon 2h sword 1/52 or 2/52 in hard mode
  local rottenFang = initialRottenFang--Rotten fang 1/2500 or 1/500 in hard mode with a threshold of 500
  math.randomseed(os.time())
  if initialHardMode == 1 then
    for i=1,kills do
      local clingyMoleHMRNG = math.random(1, 52)
      local dragon2hSwordHMRNG = math.random(1, 52)
      if clingyMoleHMRNG >= 1 and clingyMoleHMRNG <= 10 then
        clingyMole = clingyMole + 1
      end
      if dragon2hSwordHMRNG >= 1 and dragon2hSwordHMRNG <= 2 then
        dragon2hSword = dragon2hSword + 1
      end
      rottenFang = rottenFang + petRNG(500, 500, killCount)
      killCount = killCount + 1
      if clingyMole >= 1 and dragon2hSword >= 1 and rottenFang >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        clingyMole = initialClingyMole
        dragon2hSword = initialDragon2hSword
        rottenFang = initialRottenFang
      end
    end
  else
    for i=1,kills do
      local clingyMoleRNG = math.random(1, 52)
      local dragon2hSwordRNG = math.random(1, 52)
      if clingyMoleRNG >= 1 and clingyMoleRNG <= 5 then
        clingyMole = clingyMole + 1
      end
      if dragon2hSwordRNG == 1 then
        dragon2hSword = dragon2hSword + 1
      end
      rottenFang = rottenFang + petRNG(2500, 500, killCount)
      killCount = killCount + 1
      if clingyMole >= 1 and dragon2hSword >= 1 and rottenFang >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        clingyMole = initialClingyMole
        dragon2hSword = initialDragon2hSword
        rottenFang = initialRottenFang
      end
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function Gregorovic(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialChallengeMode = tonumber(args.challengeModeGregorovic)
  local initialReputation = tonumber(args.reputationGregorovic)
  local initialSliskeanEssence = tonumber(args.sliskeanEssence)
  local initialDormantAnimaCoreHelm = tonumber(args.dormantAnimaCoreHelmGregorovic)
  local initialDormantAnimaCoreBody = tonumber(args.dormantAnimaCoreBodyGregorovic)
  local initialDormantAnimaCoreLegs = tonumber(args.dormantAnimaCoreLegsGregorovic)
  local initialCrestOfSliske = tonumber(args.crestOfSliske)
  local initialShadowGlaive = tonumber(args.shadowGlaive)
  local initialOffHandShadowGlaive = tonumber(args.offHandShadowGlaive)
  local initialFacelessMask = tonumber(args.facelessMask)
  local sliskeanEssence = initialSliskeanEssence--Sliskean essence 1/128 at 0% reputation, subtract 16 from the denominator for every 25% additional reputation
  local dormantAnimaCoreHelm = initialDormantAnimaCoreHelm--Dormant Anima Core helm 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local dormantAnimaCoreBody = initialDormantAnimaCoreBody--Dormant Anima Core body 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local dormantAnimaCoreLegs = initialDormantAnimaCoreLegs--Dormant Anima Core legs 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local crestOfSliske = initialCrestOfSliske--Crest of Sliske 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local shadowGlaive = initialShadowGlaive--Shadow glaive 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local offHandShadowGlaive = initialOffHandShadowGlaive--Off-hand shadow glaive 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local facelessMask = initialFacelessMask--Faceless mask 1/2000 or 1/1000 in challenge mode with a threshold of 400
  math.randomseed(os.time())
  if initialChallengeMode == 1 then
    local essenceDropRate = math.floor((128 - (initialReputation * 16)) * ((90 - initialReputation * 5) / 100))
    local uniqueTableDropRate = math.floor((512 - (initialReputation * 64)) * ((90 - initialReputation * 5) / 100))
    for i=1,kills do
      local essenseTableRNG = math.random(1, essenceDropRate)
      local uniqueTableRNG = math.random(1, uniqueTableDropRate)
      if essenseTableRNG == 1 then
        sliskeanEssence = sliskeanEssence + 1
      end
      if uniqueTableRNG == 1 then
        dormantAnimaCoreHelm = dormantAnimaCoreHelm + 1
      elseif uniqueTableRNG == 2 then
        dormantAnimaCoreBody = dormantAnimaCoreBody + 1
      elseif uniqueTableRNG == 3 then
        dormantAnimaCoreLegs = dormantAnimaCoreLegs + 1
      elseif uniqueTableRNG == 4 then
        crestOfSliske = crestOfSliske + 1
      elseif uniqueTableRNG == 5 then
        shadowGlaive = shadowGlaive + 1
      elseif uniqueTableRNG == 6 then
        offHandShadowGlaive = offHandShadowGlaive + 1
      end
      facelessMask = facelessMask + petRNG(1000, 400, killCount)
      killCount = killCount + 1
      if sliskeanEssence >= 1 and dormantAnimaCoreHelm >= 1 and dormantAnimaCoreBody >= 1 and dormantAnimaCoreLegs >= 1 and crestOfSliske >= 1 and shadowGlaive >= 1 and offHandShadowGlaive >= 1 and facelessMask >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        sliskeanEssence = initialSliskeanEssence
        dormantAnimaCoreHelm = initialDormantAnimaCoreHelm
        dormantAnimaCoreBody = initialDormantAnimaCoreBody
        dormantAnimaCoreLegs = initialDormantAnimaCoreLegs
        crestOfSliske = initialCrestOfSliske
        shadowGlaive = initialShadowGlaive
        offHandShadowGlaive = initialOffHandShadowGlaive
        facelessMask = initialFacelessMask
      end
    end
  else
    local essenceDropRate = math.floor((128 - (initialReputation * 16)))
    local uniqueTableDropRate = math.floor((512 - (initialReputation * 64)))
    for i=1,kills do
      local essenseTableRNG = math.random(1, essenceDropRate)
      local uniqueTableRNG = math.random(1, uniqueTableDropRate)
      if essenseTableRNG == 1 then
        sliskeanEssence = sliskeanEssence + 1
      end
      if uniqueTableRNG == 1 then
        dormantAnimaCoreHelm = dormantAnimaCoreHelm + 1
      elseif uniqueTableRNG == 2 then
        dormantAnimaCoreBody = dormantAnimaCoreBody + 1
      elseif uniqueTableRNG == 3 then
        dormantAnimaCoreLegs = dormantAnimaCoreLegs + 1
      elseif uniqueTableRNG == 4 then
        crestOfSliske = crestOfSliske + 1
      elseif uniqueTableRNG == 5 then
        shadowGlaive = shadowGlaive + 1
      elseif uniqueTableRNG == 6 then
        offHandShadowGlaive = offHandShadowGlaive + 1
      end
      facelessMask = facelessMask + petRNG(2000, 400, killCount)
      killCount = killCount + 1
      if sliskeanEssence >= 1 and dormantAnimaCoreHelm >= 1 and dormantAnimaCoreBody >= 1 and dormantAnimaCoreLegs >= 1 and crestOfSliske >= 1 and shadowGlaive >= 1 and offHandShadowGlaive >= 1 and facelessMask >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        sliskeanEssence = initialSliskeanEssence
        dormantAnimaCoreHelm = initialDormantAnimaCoreHelm
        dormantAnimaCoreBody = initialDormantAnimaCoreBody
        dormantAnimaCoreLegs = initialDormantAnimaCoreLegs
        crestOfSliske = initialCrestOfSliske
        shadowGlaive = initialShadowGlaive
        offHandShadowGlaive = initialOffHandShadowGlaive
        facelessMask = initialFacelessMask
      end
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function Helwyr(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialChallengeMode = tonumber(args.challengeModeHelwyr)
  local initialReputation = tonumber(args.reputationHelwyr)
  local initialSerenicEssence = tonumber(args.serenicEssence)
  local initialDormantAnimaCoreHelm = tonumber(args.dormantAnimaCoreHelmHelwyr)
  local initialDormantAnimaCoreBody = tonumber(args.dormantAnimaCoreBodyHelwyr)
  local initialDormantAnimaCoreLegs = tonumber(args.dormantAnimaCoreLegsHelwyr)
  local initialCrestOfSeren = tonumber(args.crestOfSeren)
  local initialWandOfTheCywirElders = tonumber(args.wandOfTheCywirElders)
  local initialOrbOfTheCywirElders = tonumber(args.orbOfTheCywirElders)
  local initialTwistedAntler = tonumber(args.twistedAntler)
  local serenicEssence = initialSerenicEssence--Serenic essence 1/128 at 0% reputation, subtract 16 from the denominator for every 25% additional reputation
  local dormantAnimaCoreHelm = initialDormantAnimaCoreHelm--Dormant Anima Core helm 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local dormantAnimaCoreBody = initialDormantAnimaCoreBody--Dormant Anima Core body 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local dormantAnimaCoreLegs = initialDormantAnimaCoreLegs--Dormant Anima Core legs 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local crestOfSeren = initialCrestOfSeren--Crest of Seren 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local wandOfTheCywirElders = initialWandOfTheCywirElders--Wand of the Cywir elders 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local orbOfTheCywirElders = initialOrbOfTheCywirElders--Orb of the Cywir elders 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local twistedAntler = initialTwistedAntler--Twisted antler 1/2000 or 1/1000 in challenge mode with a threshold of 400
  math.randomseed(os.time())
  if initialChallengeMode == 1 then
    local essenceDropRate = math.floor((128 - (initialReputation * 16)) * ((90 - initialReputation * 5) / 100))
    local uniqueTableDropRate = math.floor((512 - (initialReputation * 64)) * ((90 - initialReputation * 5) / 100))
    for i=1,kills do
      local essenseTableRNG = math.random(1, essenceDropRate)
      local uniqueTableRNG = math.random(1, uniqueTableDropRate)
      if essenseTableRNG == 1 then
        serenicEssence = serenicEssence + 1
      end
      if uniqueTableRNG == 1 then
        dormantAnimaCoreHelm = dormantAnimaCoreHelm + 1
      elseif uniqueTableRNG == 2 then
        dormantAnimaCoreBody = dormantAnimaCoreBody + 1
      elseif uniqueTableRNG == 3 then
        dormantAnimaCoreLegs = dormantAnimaCoreLegs + 1
      elseif uniqueTableRNG == 4 then
        crestOfSeren = crestOfSeren + 1
      elseif uniqueTableRNG == 5 then
        wandOfTheCywirElders = wandOfTheCywirElders + 1
      elseif uniqueTableRNG == 6 then
        orbOfTheCywirElders = orbOfTheCywirElders + 1
      end
      twistedAntler = twistedAntler + petRNG(1000, 400, killCount)
      killCount = killCount + 1
      if serenicEssence >= 1 and dormantAnimaCoreHelm >= 1 and dormantAnimaCoreBody >= 1 and dormantAnimaCoreLegs >= 1 and crestOfSeren >= 1 and wandOfTheCywirElders >= 1 and orbOfTheCywirElders >= 1 and twistedAntler >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        serenicEssence = initialSerenicEssence
        dormantAnimaCoreHelm = initialDormantAnimaCoreHelm
        dormantAnimaCoreBody = initialDormantAnimaCoreBody
        dormantAnimaCoreLegs = initialDormantAnimaCoreLegs
        crestOfSeren = initialCrestOfSeren
        wandOfTheCywirElders = initialWandOfTheCywirElders
        orbOfTheCywirElders = initialOrbOfTheCywirElders
        twistedAntler = initialTwistedAntler
      end
    end
  else
    local essenceDropRate = math.floor((128 - (initialReputation * 16)))
    local uniqueTableDropRate = math.floor((512 - (initialReputation * 64)))
    for i=1,kills do
      local essenseTableRNG = math.random(1, essenceDropRate)
      local uniqueTableRNG = math.random(1, uniqueTableDropRate)
      if essenseTableRNG == 1 then
        serenicEssence = serenicEssence + 1
      end
      if uniqueTableRNG == 1 then
        dormantAnimaCoreHelm = dormantAnimaCoreHelm + 1
      elseif uniqueTableRNG == 2 then
        dormantAnimaCoreBody = dormantAnimaCoreBody + 1
      elseif uniqueTableRNG == 3 then
        dormantAnimaCoreLegs = dormantAnimaCoreLegs + 1
      elseif uniqueTableRNG == 4 then
        crestOfSeren = crestOfSeren + 1
      elseif uniqueTableRNG == 5 then
        wandOfTheCywirElders = wandOfTheCywirElders + 1
      elseif uniqueTableRNG == 6 then
        orbOfTheCywirElders = orbOfTheCywirElders + 1
      end
      twistedAntler = twistedAntler + petRNG(2000, 400, killCount)
      killCount = killCount + 1
      if serenicEssence >= 1 and dormantAnimaCoreHelm >= 1 and dormantAnimaCoreBody >= 1 and dormantAnimaCoreLegs >= 1 and crestOfSeren >= 1 and wandOfTheCywirElders >= 1 and orbOfTheCywirElders >= 1 and twistedAntler >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        serenicEssence = initialSerenicEssence
        dormantAnimaCoreHelm = initialDormantAnimaCoreHelm
        dormantAnimaCoreBody = initialDormantAnimaCoreBody
        dormantAnimaCoreLegs = initialDormantAnimaCoreLegs
        crestOfSeren = initialCrestOfSeren
        wandOfTheCywirElders = initialWandOfTheCywirElders
        orbOfTheCywirElders = initialOrbOfTheCywirElders
        twistedAntler = initialTwistedAntler
      end
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function KalphiteKing(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialDrygoreRapier = tonumber(args.drygoreRapier)
  local initialDrygoreLongsword = tonumber(args.drygoreLongsword)
  local initialDrygoreMace = tonumber(args.drygoreMace)
  local initialOffHandDrygoreRapier = tonumber(args.offHandDrygoreRapier)
  local initialOffHandDrygoreLongsword = tonumber(args.offHandDrygoreLongsword)
  local initialOffHandDrygoreMace = tonumber(args.offHandDrygoreMace)
  local initialPerfectChitin = tonumber(args.perfectChitin)
  local initialKalphiteClaw = tonumber(args.kalphiteClaw)
  local drygoreRapier = initialDrygoreRapier--Drygore rapier 1/128 then 1/2
  local drygoreLongsword = initialDrygoreLongsword--Drygore longsword 1/128 then 1/2
  local drygoreMace = initialDrygoreMace--Drygore mace 1/128 then 1/2
  local offHandDrygoreRapier = initialOffHandDrygoreRapier--Off-hand drygore rapier 1/128 then 1/2
  local offHandDrygoreLongsword = initialOffHandDrygoreLongsword--Off-hand drygore longsword 1/128 then 1/2
  local offHandDrygoreMace = initialOffHandDrygoreMace--Off-hand drygore mace 1/128 then 1/2
  local perfectChitin = initialPerfectChitin--Perfect chitin 1/50
  local kalphiteClaw = initialKalphiteClaw--Kalphite claw 1/2000 with a threshold of 400
  math.randomseed(os.time())
  for i=1,kills do
    local mainTableRNG = math.random(1, 128)
    local perfectChitinRNG = math.random(1, 50)
    if mainTableRNG == 1 then
      if math.random(1, 2) == 1 then
        drygoreRapier = drygoreRapier + 1
      else
        offHandDrygoreRapier = offHandDrygoreRapier + 1
      end
    elseif mainTableRNG == 2 then
      if math.random(1, 2) == 1 then
        drygoreLongsword = drygoreLongsword + 1
      else
        offHandDrygoreLongsword = offHandDrygoreLongsword + 1
      end
    elseif mainTableRNG == 3 then
      if math.random(1, 2) == 1 then
        drygoreMace = drygoreMace + 1
      else
        offHandDrygoreMace = offHandDrygoreMace + 1
      end
    end
    if perfectChitinRNG == 1 then
      perfectChitin = perfectChitin + 1
    end
    kalphiteClaw = kalphiteClaw + petRNG(2000, 400, killCount)
    killCount = killCount + 1
    if drygoreRapier >=1 and drygoreLongsword >= 1 and drygoreMace >= 1 and offHandDrygoreRapier >= 1 and offHandDrygoreLongsword >= 1 and offHandDrygoreMace >= 1 and perfectChitin >= 1 and kalphiteClaw >= 1 then
      killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
      drygoreRapier = initialDrygoreRapier
      drygoreLongsword = initialDrygoreLongsword
      drygoreMace = initialDrygoreMace
      offHandDrygoreRapier = initialOffHandDrygoreRapier
      offHandDrygoreLongsword = initialOffHandDrygoreLongsword
      offHandDrygoreMace = initialOffHandDrygoreMace
      perfectChitin = initialPerfectChitin
      kalphiteClaw = initialKalphiteClaw
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function KalphiteQueen(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialExiledKalphiteQueen = tonumber(args.exiledKalphiteQueen)
  local initialDragonChainbody = tonumber(args.dragonChainbody)
  local initialDragon2hSword = tonumber(args.dragon2hSwordKalphiteQueen)
  local initialKalphiteQueenHead = tonumber(args.kalphiteQueenHead)
  local initialKalphiteEgg = tonumber(args.kalphiteEgg)
  local dragonChainbody = initialDragonChainbody--Dragon chainbody 1/128
  local dragon2hSword = initialDragon2hSword--Dragon 2h sword 1/128 then 1/2 or 1/128 in hard mode
  local kalphiteQueenHead = initialKalphiteQueenHead--Kalphite queen head 1/128
  local kalphiteEgg = initialKalphiteEgg--Kalphite egg 1/2500 with a threshold of 500
  math.randomseed(os.time())
  if initialExiledKalphiteQueen == 1 then
    for i=1,kills do
      local mainTableRNG = math.random(1, 128)
      local kalphiteQueenHeadRNG = math.random(1, 128)
      if mainTableRNG == 1 then
        dragonChainbody = dragonChainbody +1
      elseif mainTableRNG == 2 then
        dragon2hSword = dragon2hSword +1
      end
      if kalphiteQueenHeadRNG == 1 then
        kalphiteQueenHead = kalphiteQueenHead +1
      end
      kalphiteEgg = kalphiteEgg + petRNG(2500, 500, killCount)
      killCount = killCount + 1
      if kalphiteEgg >= 1 and dragonChainbody >= 1 and dragon2hSword >= 1 and kalphiteQueenHead >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        kalphiteEgg = initialKalphiteEgg
        dragonChainbody = initialDragonChainbody
        dragon2hSword = initialDragon2hSword
        kalphiteQueenHead = initialKalphiteQueenHead
      end
    end
  else
    for i=1,kills do
      local mainTableRNG = math.random(1, 128)
      local kalphiteQueenHeadRNG = math.random(1, 128)
      if mainTableRNG == 1 then
        dragonChainbody = dragonChainbody +1
      elseif mainTableRNG == 2 then
        if math.random(1, 2) == 1 then
          dragon2hSword = dragon2hSword +1
        end
      end
      if kalphiteQueenHeadRNG == 1 then
        kalphiteQueenHead = kalphiteQueenHead +1
      end
      kalphiteEgg = kalphiteEgg + petRNG(2500, 500, killCount)
      killCount = killCount + 1
      if kalphiteEgg >= 1 and dragonChainbody >= 1 and dragon2hSword >= 1 and kalphiteQueenHead >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        kalphiteEgg = initialKalphiteEgg
        dragonChainbody = initialDragonChainbody
        dragon2hSword = initialDragon2hSword
        kalphiteQueenHead = initialKalphiteQueenHead
      end
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function KingBlackDragon(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialDragonRiderGloves = tonumber(args.dragonRiderGloves)
  local initialDragonRiderBoots = tonumber(args.dragonRiderBoots)
  local initialDragonKiteOrnamentKitOr = tonumber(args.dragonKiteOrnamentKitOr)
  local initialDragonKiteOrnamentKitSp = tonumber(args.dragonKiteOrnamentKitSp)
  local initialLastRiders = tonumber(args.lastRiders)
  local initialKingBlackDragonHead = tonumber(args.kingBlackDragonHead)
  local initialDraconicVisage = tonumber(args.draconicVisageKingBlackDragon)
  local initialKingBlackDragonScale = tonumber(args.kingBlackDragonScale)
  local dragonRiderGloves = initialDragonRiderGloves--Dragon rider gloves 1/500 then 1/4
  local dragonRiderBoots = initialDragonRiderBoots--Dragon rider boots 1/500 then 1/4
  local dragonKiteOrnamentKitOr = initialDragonKiteOrnamentKitOr--Dragon kite ornament kit (or) 1/500 then 1/4
  local dragonKiteOrnamentKitSp = initialDragonKiteOrnamentKitSp--Dragon kite ornament kit (sp) 1/500 then 1/4
  local lastRiders = initialLastRiders--Last riders 1/1000 - 1 denominator for every kill
  local kingBlackDragonHead = initialKingBlackDragonHead--King black dragon head 10/1280
  local draconicVisage = initialDraconicVisage--Draconic visage 1/5000
  local kingBlackDragonScale = initialKingBlackDragonScale--King black dragon scale 1/2500 with a threshold of 500
  math.randomseed(os.time())
  for i=1,kills do
    local mainTableRNG = math.random(1, 500)
    local kingBlackDragonHeadRNG = math.random(1, 1280)
    local draconicVisageRNG = math.random(1, 5000)
    if mainTableRNG == 1 then
      local uniqueTableRNG = math.random(1,4)
      if uniqueTableRNG == 1 then
        dragonRiderGloves = dragonRiderGloves + 1
      elseif uniqueTableRNG == 2 then
        dragonRiderBoots = dragonRiderBoots + 1
      elseif uniqueTableRNG == 3 then
        dragonKiteOrnamentKitOr = dragonKiteOrnamentKitOr + 1
      elseif uniqueTableRNG == 4 then
        dragonKiteOrnamentKitSp = dragonKiteOrnamentKitSp + 1
      end
    end
    if 1000 - killCount >= 1 then
      local lastRidersRNG = math.random(1, 1000 - killCount)
      if lastRidersRNG == 1 then
        lastRiders = lastRiders + 1
      end
    else
      lastRiders = lastRiders + 1
    end
    if kingBlackDragonHeadRNG >= 1 and kingBlackDragonHeadRNG <= 10 then
      kingBlackDragonHead = kingBlackDragonHead + 1
    end
    if draconicVisageRNG == 1 then
      draconicVisage = draconicVisage + 1
    end
    kingBlackDragonScale = kingBlackDragonScale + petRNG(2500, 500, killCount)
    killCount = killCount + 1
    if dragonRiderGloves >= 1 and dragonRiderBoots >= 1 and dragonKiteOrnamentKitOr >= 1 and dragonKiteOrnamentKitSp >= 1 and lastRiders >= 1 and kingBlackDragonHead >= 1 and draconicVisage >= 1 and kingBlackDragonScale >= 1 then
      killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
      dragonRiderGloves = initialDragonRiderGloves
      dragonRiderBoots = initialDragonRiderBoots
      dragonKiteOrnamentKitOr = initialDragonKiteOrnamentKitOr
      dragonKiteOrnamentKitSp = initialDragonKiteOrnamentKitSp
      lastRiders = initialLastRiders
      kingBlackDragonHead = initialKingBlackDragonHead
      draconicVisage = initialDraconicVisage
      kingBlackDragonScale = initialKingBlackDragonScale
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function KreeArra(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialHardMode = tonumber(args.hardModeKreeArra)
  local initialBodyguards = tonumber(args.flightKilisa) + tonumber(args.flockleaderGeerin) + tonumber(args.wingmanSkree)
  local initialArmadylBuckler = tonumber(args.armadylBuckler)
  local initialArmadylHelmet = tonumber(args.armadylHelmet)
  local initialArmadylChestplate = tonumber(args.armadylChestplate)
  local initialArmadylChainskirt = tonumber(args.armadylChainskirt)
  local initialArmadylGloves = tonumber(args.armadylGloves)
  local initialArmadylBoots = tonumber(args.armadylBoots)
  local initialGodswordShard1 = tonumber(args.godswordShard1KreeArra)
  local initialGodswordShard2 = tonumber(args.godswordShard2KreeArra)
  local initialGodswordShard3 = tonumber(args.godswordShard3KreeArra)
  local initialArmadylHilt = tonumber(args.armadylHilt)
  local initialArmadylsAssault = tonumber(args.armadylsAssault)
  local initialWarpriestOfArmadylHelm = tonumber(args.warpriestOfArmadylHelm)
  local initialWarpriestOfArmadylCuirass = tonumber(args.warpriestOfArmadylCuirass)
  local initialWarpriestOfArmadylGreaves = tonumber(args.warpriestOfArmadylGreaves)
  local initialWarpriestOfArmadylGauntlets = tonumber(args.warpriestOfArmadylGauntlets)
  local initialWarpriestOfArmadylBoots = tonumber(args.warpriestOfArmadylBoots)
  local initialWarpriestOfArmadylCape = tonumber(args.warpriestOfArmadylCape)
  local initialGiantFeather = tonumber(args.giantFeather)
  local armadylBuckler = initialArmadylBuckler--Armadyl buckler 2/128 then 1/6
  local armadylHelmet = initialArmadylHelmet--Armadyl helmet 2/128 then 1/6
  local armadylChestplate = initialArmadylChestplate--Armadyl chestplate 2/128 then 1/6
  local armadylChainskirt = initialArmadylChainskirt--Armadyl chainskirt 2/128 then 1/6
  local armadylGloves = initialArmadylGloves--Armadyl gloves 2/128 then 1/6
  local armadylBoots = initialArmadylBoots--Armadyl boots 2/128 then 1/6
  local godswordShard1 = initialGodswordShard1--Godsword shard 1 1/128 then 1/2 then 1/3
  local godswordShard2 = initialGodswordShard2--Godsword shard 2 1/128 then 1/2 then 1/3
  local godswordShard3 = initialGodswordShard3--Godsword shard 3 1/128 then 1/2 then 1/3
  local armadylHilt = initialArmadylHilt--Armadyl hilt 1/128 then 1/4
  local armadylsAssault = initialArmadylsAssault--Armadyl's Assault 1/1 with each of the seven unique drops
  local warpriestOfArmadylHelm = initialWarpriestOfArmadylHelm--Warpriest of Armadyl helm 1/128 then 1/6
  local warpriestOfArmadylCuirass = initialWarpriestOfArmadylCuirass--Warpriest of Armadyl cuirass 1/128 then 1/6
  local warpriestOfArmadylGreaves = initialWarpriestOfArmadylGreaves--Warpriest of Armadyl greaves 1/128 then 1/6
  local warpriestOfArmadylGauntlets = initialWarpriestOfArmadylGauntlets--Warpriest of Armadyl gauntlets 1/128 then 1/6
  local warpriestOfArmadylBoots = initialWarpriestOfArmadylBoots--Warpriest of Armadyl boots 1/128 then 1/6
  local warpriestOfArmadylCape = initialWarpriestOfArmadylCape--Warpriest of Armadyl cape 1/128 then 1/6
  local giantFeather = initialGiantFeather--Giant feather 1/5000 or 1/1000 in hard mode with a threshold of 1000
  math.randomseed(os.time())
  if initialHardMode == 1 then
    for i=1,kills do
      local mainTableRNG = math.random(1, 128)
      local warpriestTableRNG = math.random(1, 128)
      if mainTableRNG >= 1 and mainTableRNG <= 2 then
        local uniqueTableRNG = math.random(1, 6)
        if uniqueTableRNG == 1 then
          armadylBuckler = armadylBuckler + 1
          armadylsAssault = armadylsAssault + 1
        elseif uniqueTableRNG == 2 then
          armadylHelmet = armadylHelmet + 1
          armadylsAssault = armadylsAssault + 1
        elseif uniqueTableRNG == 3 then
          armadylChestplate = armadylChestplate + 1
          armadylsAssault = armadylsAssault + 1
        elseif uniqueTableRNG == 4 then
          armadylChainskirt = armadylChainskirt + 1
          armadylsAssault = armadylsAssault + 1
        elseif uniqueTableRNG == 5 then
          armadylGloves = armadylGloves + 1
          armadylsAssault = armadylsAssault + 1
        elseif uniqueTableRNG == 6 then
          armadylBoots = armadylBoots + 1
          armadylsAssault = armadylsAssault + 1
        end
      elseif mainTableRNG == 3 then
        if math.random(1, 2) == 1 then
          local godswordShardRNG = math.random(1, 3)
          if godswordShardRNG == 1 then
            godswordShard1 = godswordShard1 + 1
          elseif godswordShardRNG == 2 then
            godswordShard2 = godswordShard2 + 1
          elseif godswordShardRNG == 3 then
            godswordShard3 = godswordShard3 + 1
          end
        end
      elseif mainTableRNG == 4 then
        if math.random(1, 4) == 1 then
          armadylHilt = armadylHilt + 1
          armadylsAssault = armadylsAssault + 1
        end
      end
      if warpriestTableRNG == 1 then
        local warpriestRNG = math.random(1, 6)
        if warpriestRNG == 1 then
          warpriestOfArmadylHelm = warpriestOfArmadylHelm + 1
        elseif warpriestRNG == 2 then
          warpriestOfArmadylCuirass = warpriestOfArmadylCuirass + 1
        elseif warpriestRNG == 3 then
          warpriestOfArmadylGreaves = warpriestOfArmadylGreaves + 1
        elseif warpriestRNG == 4 then
          warpriestOfArmadylGauntlets = warpriestOfArmadylGauntlets + 1
        elseif warpriestRNG == 5 then
          warpriestOfArmadylBoots = warpriestOfArmadylBoots + 1
        elseif warpriestRNG == 6 then
          warpriestOfArmadylCape = warpriestOfArmadylCape + 1
        end
      end
      giantFeather = giantFeather + petRNG(1000, 1000, killCount)
      for i=1, initialBodyguards do
        local mainTableRNG = math.random(1, 128)
        local warpriestTableRNG = math.random(1, 128)
        if mainTableRNG == 1 then
          local uniqueTableRNG = math.random(1, 384)
          if uniqueTableRNG == 1 then
            armadylBuckler = armadylBuckler + 1
            armadylsAssault = armadylsAssault + 1
          elseif uniqueTableRNG == 2 then
            armadylHelmet = armadylHelmet + 1
            armadylsAssault = armadylsAssault + 1
          elseif uniqueTableRNG == 3 then
            armadylChestplate = armadylChestplate + 1
            armadylsAssault = armadylsAssault + 1
          elseif uniqueTableRNG == 4 then
            armadylChainskirt = armadylChainskirt + 1
            armadylsAssault = armadylsAssault + 1
          elseif uniqueTableRNG == 5 then
            armadylGloves = armadylGloves + 1
            armadylsAssault = armadylsAssault + 1
          elseif uniqueTableRNG == 6 then
            armadylBoots = armadylBoots + 1
            armadylsAssault = armadylsAssault + 1
          end
        elseif mainTableRNG == 2 then
          if math.random(1, 4) == 1 then
            local godswordShardRNG = math.random(1, 3)
            if godswordShardRNG == 1 then
              godswordShard1 = godswordShard1 + 1
            elseif godswordShardRNG == 2 then
              godswordShard2 = godswordShard2 + 1
            elseif godswordShardRNG == 3 then
              godswordShard3 = godswordShard3 + 1
            end
          end
        end
        if warpriestTableRNG == 1 then
          local warpriestRNG = math.random(1, 6)
          if warpriestRNG == 1 then
            warpriestOfArmadylHelm = warpriestOfArmadylHelm + 1
          elseif warpriestRNG == 2 then
            warpriestOfArmadylCuirass = warpriestOfArmadylCuirass + 1
          elseif warpriestRNG == 3 then
            warpriestOfArmadylGreaves = warpriestOfArmadylGreaves + 1
          elseif warpriestRNG == 4 then
            warpriestOfArmadylGauntlets = warpriestOfArmadylGauntlets + 1
          elseif warpriestRNG == 5 then
            warpriestOfArmadylBoots = warpriestOfArmadylBoots + 1
          elseif warpriestRNG == 6 then
            warpriestOfArmadylCape = warpriestOfArmadylCape + 1
          end
        end
      end
      killCount = killCount + 1
      if armadylBuckler >= 1 and armadylHelmet >= 1 and armadylChestplate >= 1 and armadylChainskirt >= 1 and armadylGloves >= 1 and armadylBoots >= 1 and godswordShard1 >= 1 and godswordShard2 >= 1 and godswordShard3 >= 1 and armadylHilt >= 1 and armadylsAssault >= 1 and warpriestOfArmadylHelm >= 1 and warpriestOfArmadylCuirass >= 1 and warpriestOfArmadylGreaves >= 1 and warpriestOfArmadylGauntlets >= 1 and warpriestOfArmadylBoots >= 1 and warpriestOfArmadylCape >= 1 and giantFeather >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        armadylBuckler = initialArmadylBuckler
        armadylHelmet = initialArmadylHelmet
        armadylChestplate = initialArmadylChestplate
        armadylChainskirt = initialArmadylChainskirt
        armadylGloves = initialArmadylGloves
        armadylBoots = initialArmadylBoots
        godswordShard1 = initialGodswordShard1
        godswordShard2 = initialGodswordShard2
        godswordShard3 = initialGodswordShard3
        armadylHilt = initialArmadylHilt
        armadylsAssault = initialArmadylsAssault
        warpriestOfArmadylHelm = initialWarpriestOfArmadylHelm
        warpriestOfArmadylCuirass = initialWarpriestOfArmadylCuirass
        warpriestOfArmadylGreaves = initialWarpriestOfArmadylGreaves
        warpriestOfArmadylGauntlets = initialWarpriestOfArmadylGauntlets
        warpriestOfArmadylBoots = initialWarpriestOfArmadylBoots
        warpriestOfArmadylCape = initialWarpriestOfArmadylCape
        giantFeather = initialGiantFeather
      end
    end
  else
    for i=1,kills do
      local mainTableRNG = math.random(1, 128)
      local warpriestTableRNG = math.random(1, 128)
      if mainTableRNG >= 1 and mainTableRNG <= 2 then
        local uniqueTableRNG = math.random(1, 6)
        if uniqueTableRNG == 1 then
          armadylBuckler = armadylBuckler + 1
          armadylsAssault = armadylsAssault + 1
        elseif uniqueTableRNG == 2 then
          armadylHelmet = armadylHelmet + 1
          armadylsAssault = armadylsAssault + 1
        elseif uniqueTableRNG == 3 then
          armadylChestplate = armadylChestplate + 1
          armadylsAssault = armadylsAssault + 1
        elseif uniqueTableRNG == 4 then
          armadylChainskirt = armadylChainskirt + 1
          armadylsAssault = armadylsAssault + 1
        elseif uniqueTableRNG == 5 then
          armadylGloves = armadylGloves + 1
          armadylsAssault = armadylsAssault + 1
        elseif uniqueTableRNG == 6 then
          armadylBoots = armadylBoots + 1
          armadylsAssault = armadylsAssault + 1
        end
      elseif mainTableRNG == 3 then
        if math.random(1, 2) == 1 then
          local godswordShardRNG = math.random(1, 3)
          if godswordShardRNG == 1 then
            godswordShard1 = godswordShard1 + 1
          elseif godswordShardRNG == 2 then
            godswordShard2 = godswordShard2 + 1
          elseif godswordShardRNG == 3 then
            godswordShard3 = godswordShard3 + 1
          end
        end
      elseif mainTableRNG == 4 then
        if math.random(1, 4) == 1 then
          armadylHilt = armadylHilt + 1
          armadylsAssault = armadylsAssault + 1
        end
      end
      if warpriestTableRNG == 1 then
        local warpriestRNG = math.random(1, 6)
        if warpriestRNG == 1 then
          warpriestOfArmadylHelm = warpriestOfArmadylHelm + 1
        elseif warpriestRNG == 2 then
          warpriestOfArmadylCuirass = warpriestOfArmadylCuirass + 1
        elseif warpriestRNG == 3 then
          warpriestOfArmadylGreaves = warpriestOfArmadylGreaves + 1
        elseif warpriestRNG == 4 then
          warpriestOfArmadylGauntlets = warpriestOfArmadylGauntlets + 1
        elseif warpriestRNG == 5 then
          warpriestOfArmadylBoots = warpriestOfArmadylBoots + 1
        elseif warpriestRNG == 6 then
          warpriestOfArmadylCape = warpriestOfArmadylCape + 1
        end
      end
      giantFeather = giantFeather + petRNG(5000, 1000, killCount)
      for i=1, initialBodyguards do
        local mainTableRNG = math.random(1, 128)
        local warpriestTableRNG = math.random(1, 128)
        if mainTableRNG == 1 then
          local uniqueTableRNG = math.random(1, 384)
          if uniqueTableRNG == 1 then
            armadylBuckler = armadylBuckler + 1
            armadylsAssault = armadylsAssault + 1
          elseif uniqueTableRNG == 2 then
            armadylHelmet = armadylHelmet + 1
            armadylsAssault = armadylsAssault + 1
          elseif uniqueTableRNG == 3 then
            armadylChestplate = armadylChestplate + 1
            armadylsAssault = armadylsAssault + 1
          elseif uniqueTableRNG == 4 then
            armadylChainskirt = armadylChainskirt + 1
            armadylsAssault = armadylsAssault + 1
          elseif uniqueTableRNG == 5 then
            armadylGloves = armadylGloves + 1
            armadylsAssault = armadylsAssault + 1
          elseif uniqueTableRNG == 6 then
            armadylBoots = armadylBoots + 1
            armadylsAssault = armadylsAssault + 1
          end
        elseif mainTableRNG == 2 then
          if math.random(1, 4) == 1 then
            local godswordShardRNG = math.random(1, 3)
            if godswordShardRNG == 1 then
              godswordShard1 = godswordShard1 + 1
            elseif godswordShardRNG == 2 then
              godswordShard2 = godswordShard2 + 1
            elseif godswordShardRNG == 3 then
              godswordShard3 = godswordShard3 + 1
            end
          end
        end
        if warpriestTableRNG == 1 then
          local warpriestRNG = math.random(1, 6)
          if warpriestRNG == 1 then
            warpriestOfArmadylHelm = warpriestOfArmadylHelm + 1
          elseif warpriestRNG == 2 then
            warpriestOfArmadylCuirass = warpriestOfArmadylCuirass + 1
          elseif warpriestRNG == 3 then
            warpriestOfArmadylGreaves = warpriestOfArmadylGreaves + 1
          elseif warpriestRNG == 4 then
            warpriestOfArmadylGauntlets = warpriestOfArmadylGauntlets + 1
          elseif warpriestRNG == 5 then
            warpriestOfArmadylBoots = warpriestOfArmadylBoots + 1
          elseif warpriestRNG == 6 then
            warpriestOfArmadylCape = warpriestOfArmadylCape + 1
          end
        end
      end
      killCount = killCount + 1
      if armadylBuckler >= 1 and armadylHelmet >= 1 and armadylChestplate >= 1 and armadylChainskirt >= 1 and armadylGloves >= 1 and armadylBoots >= 1 and godswordShard1 >= 1 and godswordShard2 >= 1 and godswordShard3 >= 1 and armadylHilt >= 1 and armadylsAssault >= 1 and warpriestOfArmadylHelm >= 1 and warpriestOfArmadylCuirass >= 1 and warpriestOfArmadylGreaves >= 1 and warpriestOfArmadylGauntlets >= 1 and warpriestOfArmadylBoots >= 1 and warpriestOfArmadylCape >= 1 and giantFeather >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        armadylBuckler = initialArmadylBuckler
        armadylHelmet = initialArmadylHelmet
        armadylChestplate = initialArmadylChestplate
        armadylChainskirt = initialArmadylChainskirt
        armadylGloves = initialArmadylGloves
        armadylBoots = initialArmadylBoots
        godswordShard1 = initialGodswordShard1
        godswordShard2 = initialGodswordShard2
        godswordShard3 = initialGodswordShard3
        armadylHilt = initialArmadylHilt
        armadylsAssault = initialArmadylsAssault
        warpriestOfArmadylHelm = initialWarpriestOfArmadylHelm
        warpriestOfArmadylCuirass = initialWarpriestOfArmadylCuirass
        warpriestOfArmadylGreaves = initialWarpriestOfArmadylGreaves
        warpriestOfArmadylGauntlets = initialWarpriestOfArmadylGauntlets
        warpriestOfArmadylBoots = initialWarpriestOfArmadylBoots
        warpriestOfArmadylCape = initialWarpriestOfArmadylCape
        giantFeather = initialGiantFeather
      end
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function KRilTsutsaroth(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialHardMode = tonumber(args.hardModeKRilTsutsaroth)
  local initialBodyguards = tonumber(args.tstanonKarlak) + tonumber(args.zaklNGritch) + tonumber(args.balfrugKreeyath)
  local initialZamorakianSpear = tonumber(args.zamorakianSpear)
  local initialSteamBattlestaff = tonumber(args.steamBattlestaff)
  local initialWardOfSubjugation = tonumber(args.wardOfSubjugation)
  local initialHoodOfSubjugation = tonumber(args.hoodOfSubjugation)
  local initialGarbOfSubjugation = tonumber(args.garbOfSubjugation)
  local initialGownOfSubjugation = tonumber(args.gownOfSubjugation)
  local initialGlovesOfSubjugation = tonumber(args.glovesOfSubjugation)
  local initialBootsOfSubjugation = tonumber(args.bootsOfSubjugation)
  local initialGodswordShard1 = tonumber(args.godswordShard1KRilTsutsaroth)
  local initialGodswordShard2 = tonumber(args.godswordShard2KRilTsutsaroth)
  local initialGodswordShard3 = tonumber(args.godswordShard3KRilTsutsaroth)
  local initialZamorakHilt = tonumber(args.zamorakHilt)
  local initialRazuleisTale = tonumber(args.razuleisTale)
  local initialWarpriestOfZamorakHelm = tonumber(args.warpriestOfZamorakHelm)
  local initialWarpriestOfZamorakCuirass = tonumber(args.warpriestOfZamorakCuirass)
  local initialWarpriestOfZamorakGreaves = tonumber(args.warpriestOfZamorakGreaves)
  local initialWarpriestOfZamorakGauntlets = tonumber(args.warpriestOfZamorakGauntlets)
  local initialWarpriestOfZamorakBoots = tonumber(args.warpriestOfZamorakBoots)
  local initialWarpriestOfZamorakCape = tonumber(args.warpriestOfZamorakCape)
  local initialSeveredHoof = tonumber(args.severedHoof)
  local zamorakianSpear = initialZamorakianSpear--Zamorakian spear 2/128 then 1/8
  local steamBattlestaff = initialSteamBattlestaff--Steam battlestaff 2/128 then 1/8
  local wardOfSubjugation = initialWardOfSubjugation--Ward of subjugation 2/128 then 1/8
  local hoodOfSubjugation = initialHoodOfSubjugation--Hood of subjugation 2/128 then 1/8
  local garbOfSubjugation = initialGarbOfSubjugation--Garb of subjugation 2/128 then 1/8
  local gownOfSubjugation = initialGownOfSubjugation--Gown of subjugation 2/128 then 1/8
  local glovesOfSubjugation = initialGlovesOfSubjugation--Gloves of subjugation 2/128 then 1/8
  local bootsOfSubjugation = initialBootsOfSubjugation--Boots of subjugation 2/128 then 1/8
  local godswordShard1 = initialGodswordShard1--Godsword shard 1 1/128 then 1/2 then 1/3
  local godswordShard2 = initialGodswordShard2--Godsword shard 2 1/128 then 1/2 then 1/3
  local godswordShard3 = initialGodswordShard3--Godsword shard 3 1/128 then 1/2 then 1/3
  local zamorakHilt = initialZamorakHilt--Zamorak hilt 1/128 then 1/4
  local razuleisTale = initialRazuleisTale--Razulei's Tale 1/1 with each of the nine unique drops
  local warpriestOfZamorakHelm = initialWarpriestOfZamorakHelm--Warpriest of Zamorak helm 1/128 then 1/6
  local warpriestOfZamorakCuirass = initialWarpriestOfZamorakCuirass--Warpriest of Zamorak cuirass 1/128 then 1/6
  local warpriestOfZamorakGreaves = initialWarpriestOfZamorakGreaves--Warpriest of Zamorak greaves 1/128 then 1/6
  local warpriestOfZamorakGauntlets = initialWarpriestOfZamorakGauntlets--Warpriest of Zamorak gauntlets 1/128 then 1/6
  local warpriestOfZamorakBoots = initialWarpriestOfZamorakBoots--Warpriest of Zamorak boots 1/128 then 1/6
  local warpriestOfZamorakCape = initialWarpriestOfZamorakCape--Warpriest of Zamorak cape 1/128 then 1/6
  local severedHoof = initialSeveredHoof--Severed hoof 1/5000 or 1/1000 in hard mode with a threshold of 1000
  math.randomseed(os.time())
  if initialHardMode == 1 then
    for i=1,kills do
      local mainTableRNG = math.random(1, 128)
      local warpriestTableRNG = math.random(1, 128)
      if mainTableRNG >= 1 and mainTableRNG <= 2 then
        local uniqueTableRNG = math.random(1, 8)
        if uniqueTableRNG == 1 then
          zamorakianSpear = zamorakianSpear + 1
          razuleisTale = razuleisTale + 1
        elseif uniqueTableRNG == 2 then
          steamBattlestaff = steamBattlestaff + 1
          razuleisTale = razuleisTale + 1
        elseif uniqueTableRNG == 3 then
          wardOfSubjugation = wardOfSubjugation + 1
          razuleisTale = razuleisTale + 1
        elseif uniqueTableRNG == 4 then
          hoodOfSubjugation = hoodOfSubjugation + 1
          razuleisTale = razuleisTale + 1
        elseif uniqueTableRNG == 5 then
          garbOfSubjugation = garbOfSubjugation + 1
          razuleisTale = razuleisTale + 1
        elseif uniqueTableRNG == 6 then
          gownOfSubjugation = gownOfSubjugation + 1
          razuleisTale = razuleisTale + 1
        elseif uniqueTableRNG == 7 then
          glovesOfSubjugation = glovesOfSubjugation + 1
          razuleisTale = razuleisTale + 1
        elseif uniqueTableRNG == 8 then
          bootsOfSubjugation = bootsOfSubjugation + 1
          razuleisTale = razuleisTale + 1
        end
      elseif mainTableRNG == 3 then
        if math.random(1, 2) == 1 then
          local godswordShardRNG = math.random(1, 3)
          if godswordShardRNG == 1 then
            godswordShard1 = godswordShard1 + 1
          elseif godswordShardRNG == 2 then
            godswordShard2 = godswordShard2 + 1
          elseif godswordShardRNG == 3 then
            godswordShard3 = godswordShard3 + 1
          end
        end
      elseif mainTableRNG == 4 then
        if math.random(1, 4) == 1 then
          zamorakHilt = zamorakHilt + 1
          razuleisTale = razuleisTale + 1
        end
      end
      if warpriestTableRNG == 1 then
        local warpriestRNG = math.random(1, 6)
        if warpriestRNG == 1 then
          warpriestOfZamorakHelm = warpriestOfZamorakHelm + 1
        elseif warpriestRNG == 2 then
          warpriestOfZamorakCuirass = warpriestOfZamorakCuirass + 1
        elseif warpriestRNG == 3 then
          warpriestOfZamorakGreaves = warpriestOfZamorakGreaves + 1
        elseif warpriestRNG == 4 then
          warpriestOfZamorakGauntlets = warpriestOfZamorakGauntlets + 1
        elseif warpriestRNG == 5 then
          warpriestOfZamorakBoots = warpriestOfZamorakBoots + 1
        elseif warpriestRNG == 6 then
          warpriestOfZamorakCape = warpriestOfZamorakCape + 1
        end
      end
      severedHoof = severedHoof + petRNG(1000, 1000, killCount)
      for i=1, initialBodyguards do
        local mainTableRNG = math.random(1, 128)
        local warpriestTableRNG = math.random(1, 128)
        if mainTableRNG == 1 then
          local uniqueTableRNG = math.random(1, 512)
          if uniqueTableRNG == 1 then
            zamorakianSpear = zamorakianSpear + 1
            razuleisTale = razuleisTale + 1
          elseif uniqueTableRNG == 2 then
            steamBattlestaff = steamBattlestaff + 1
            razuleisTale = razuleisTale + 1
          elseif uniqueTableRNG == 3 then
            wardOfSubjugation = wardOfSubjugation + 1
            razuleisTale = razuleisTale + 1
          elseif uniqueTableRNG == 4 then
            hoodOfSubjugation = hoodOfSubjugation + 1
            razuleisTale = razuleisTale + 1
          elseif uniqueTableRNG == 5 then
            garbOfSubjugation = garbOfSubjugation + 1
            razuleisTale = razuleisTale + 1
          elseif uniqueTableRNG == 6 then
            gownOfSubjugation = gownOfSubjugation + 1
            razuleisTale = razuleisTale + 1
          elseif uniqueTableRNG == 7 then
            glovesOfSubjugation = glovesOfSubjugation + 1
            razuleisTale = razuleisTale + 1
          elseif uniqueTableRNG == 8 then
            bootsOfSubjugation = bootsOfSubjugation + 1
            razuleisTale = razuleisTale + 1
          end
        elseif mainTableRNG == 2 then
          if math.random(1, 4) == 1 then
            local godswordShardRNG = math.random(1, 3)
            if godswordShardRNG == 1 then
              godswordShard1 = godswordShard1 + 1
            elseif godswordShardRNG == 2 then
              godswordShard2 = godswordShard2 + 1
            elseif godswordShardRNG == 3 then
              godswordShard3 = godswordShard3 + 1
            end
          end
        end
        if warpriestTableRNG == 1 then
          local warpriestRNG = math.random(1, 6)
          if warpriestRNG == 1 then
            warpriestOfZamorakHelm = warpriestOfZamorakHelm + 1
          elseif warpriestRNG == 2 then
            warpriestOfZamorakCuirass = warpriestOfZamorakCuirass + 1
          elseif warpriestRNG == 3 then
            warpriestOfZamorakGreaves = warpriestOfZamorakGreaves + 1
          elseif warpriestRNG == 4 then
            warpriestOfZamorakGauntlets = warpriestOfZamorakGauntlets + 1
          elseif warpriestRNG == 5 then
            warpriestOfZamorakBoots = warpriestOfZamorakBoots + 1
          elseif warpriestRNG == 6 then
            warpriestOfZamorakCape = warpriestOfZamorakCape + 1
          end
        end
      end
      killCount = killCount + 1
      if zamorakianSpear >= 1 and steamBattlestaff >= 1 and wardOfSubjugation >= 1 and hoodOfSubjugation >= 1 and garbOfSubjugation >= 1 and gownOfSubjugation >= 1 and glovesOfSubjugation >= 1 and bootsOfSubjugation >= 1 and godswordShard1 >= 1 and godswordShard2 >= 1 and godswordShard3 >= 1 and zamorakHilt >= 1 and razuleisTale >= 1 and warpriestOfZamorakHelm >= 1 and warpriestOfZamorakCuirass >= 1 and warpriestOfZamorakGreaves >= 1 and warpriestOfZamorakGauntlets >= 1 and warpriestOfZamorakBoots >= 1 and warpriestOfZamorakCape >= 1 and severedHoof >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        zamorakianSpear = initialZamorakianSpear
        steamBattlestaff = initialSteamBattlestaff
        wardOfSubjugation = initialWardOfSubjugation
        hoodOfSubjugation = initialHoodOfSubjugation
        garbOfSubjugation = initialGarbOfSubjugation
        gownOfSubjugation = initialGownOfSubjugation
        glovesOfSubjugation = initialGlovesOfSubjugation
        bootsOfSubjugation = initialBootsOfSubjugation
        godswordShard1 = initialGodswordShard1
        godswordShard2 = initialGodswordShard2
        godswordShard3 = initialGodswordShard3
        zamorakHilt = initialZamorakHilt
        razuleisTale = initialRazuleisTale
        warpriestOfZamorakHelm = initialWarpriestOfZamorakHelm
        warpriestOfZamorakCuirass = initialWarpriestOfZamorakCuirass
        warpriestOfZamorakGreaves = initialWarpriestOfZamorakGreaves
        warpriestOfZamorakGauntlets = initialWarpriestOfZamorakGauntlets
        warpriestOfZamorakBoots = initialWarpriestOfZamorakBoots
        warpriestOfZamorakCape = initialWarpriestOfZamorakCape
        severedHoof = initialSeveredHoof
      end
    end
  else
    for i=1,kills do
      local mainTableRNG = math.random(1, 128)
      local warpriestTableRNG = math.random(1, 128)
      if mainTableRNG >= 1 and mainTableRNG <= 2 then
        local uniqueTableRNG = math.random(1, 8)
        if uniqueTableRNG == 1 then
          zamorakianSpear = zamorakianSpear + 1
          razuleisTale = razuleisTale + 1
        elseif uniqueTableRNG == 2 then
          steamBattlestaff = steamBattlestaff + 1
          razuleisTale = razuleisTale + 1
        elseif uniqueTableRNG == 3 then
          wardOfSubjugation = wardOfSubjugation + 1
          razuleisTale = razuleisTale + 1
        elseif uniqueTableRNG == 4 then
          hoodOfSubjugation = hoodOfSubjugation + 1
          razuleisTale = razuleisTale + 1
        elseif uniqueTableRNG == 5 then
          garbOfSubjugation = garbOfSubjugation + 1
          razuleisTale = razuleisTale + 1
        elseif uniqueTableRNG == 6 then
          gownOfSubjugation = gownOfSubjugation + 1
          razuleisTale = razuleisTale + 1
        elseif uniqueTableRNG == 7 then
          glovesOfSubjugation = glovesOfSubjugation + 1
          razuleisTale = razuleisTale + 1
        elseif uniqueTableRNG == 8 then
          bootsOfSubjugation = bootsOfSubjugation + 1
          razuleisTale = razuleisTale + 1
        end
      elseif mainTableRNG == 3 then
        if math.random(1, 2) == 1 then
          local godswordShardRNG = math.random(1, 3)
          if godswordShardRNG == 1 then
            godswordShard1 = godswordShard1 + 1
          elseif godswordShardRNG == 2 then
            godswordShard2 = godswordShard2 + 1
          elseif godswordShardRNG == 3 then
            godswordShard3 = godswordShard3 + 1
          end
        end
      elseif mainTableRNG == 4 then
        if math.random(1, 4) == 1 then
          zamorakHilt = zamorakHilt + 1
          razuleisTale = razuleisTale + 1
        end
      end
      if warpriestTableRNG == 1 then
        local warpriestRNG = math.random(1, 6)
        if warpriestRNG == 1 then
          warpriestOfZamorakHelm = warpriestOfZamorakHelm + 1
        elseif warpriestRNG == 2 then
          warpriestOfZamorakCuirass = warpriestOfZamorakCuirass + 1
        elseif warpriestRNG == 3 then
          warpriestOfZamorakGreaves = warpriestOfZamorakGreaves + 1
        elseif warpriestRNG == 4 then
          warpriestOfZamorakGauntlets = warpriestOfZamorakGauntlets + 1
        elseif warpriestRNG == 5 then
          warpriestOfZamorakBoots = warpriestOfZamorakBoots + 1
        elseif warpriestRNG == 6 then
          warpriestOfZamorakCape = warpriestOfZamorakCape + 1
        end
      end
      severedHoof = severedHoof + petRNG(5000, 1000, killCount)
      for i=1, initialBodyguards do
        local mainTableRNG = math.random(1, 128)
        local warpriestTableRNG = math.random(1, 128)
        if mainTableRNG == 1 then
          local uniqueTableRNG = math.random(1, 512)
          if uniqueTableRNG == 1 then
            zamorakianSpear = zamorakianSpear + 1
            razuleisTale = razuleisTale + 1
          elseif uniqueTableRNG == 2 then
            steamBattlestaff = steamBattlestaff + 1
            razuleisTale = razuleisTale + 1
          elseif uniqueTableRNG == 3 then
            wardOfSubjugation = wardOfSubjugation + 1
            razuleisTale = razuleisTale + 1
          elseif uniqueTableRNG == 4 then
            hoodOfSubjugation = hoodOfSubjugation + 1
            razuleisTale = razuleisTale + 1
          elseif uniqueTableRNG == 5 then
            garbOfSubjugation = garbOfSubjugation + 1
            razuleisTale = razuleisTale + 1
          elseif uniqueTableRNG == 6 then
            gownOfSubjugation = gownOfSubjugation + 1
            razuleisTale = razuleisTale + 1
          elseif uniqueTableRNG == 7 then
            glovesOfSubjugation = glovesOfSubjugation + 1
            razuleisTale = razuleisTale + 1
          elseif uniqueTableRNG == 8 then
            bootsOfSubjugation = bootsOfSubjugation + 1
            razuleisTale = razuleisTale + 1
          end
        elseif mainTableRNG == 2 then
          if math.random(1, 4) == 1 then
            local godswordShardRNG = math.random(1, 3)
            if godswordShardRNG == 1 then
              godswordShard1 = godswordShard1 + 1
            elseif godswordShardRNG == 2 then
              godswordShard2 = godswordShard2 + 1
            elseif godswordShardRNG == 3 then
              godswordShard3 = godswordShard3 + 1
            end
          end
        end
        if warpriestTableRNG == 1 then
          local warpriestRNG = math.random(1, 6)
          if warpriestRNG == 1 then
            warpriestOfZamorakHelm = warpriestOfZamorakHelm + 1
          elseif warpriestRNG == 2 then
            warpriestOfZamorakCuirass = warpriestOfZamorakCuirass + 1
          elseif warpriestRNG == 3 then
            warpriestOfZamorakGreaves = warpriestOfZamorakGreaves + 1
          elseif warpriestRNG == 4 then
            warpriestOfZamorakGauntlets = warpriestOfZamorakGauntlets + 1
          elseif warpriestRNG == 5 then
            warpriestOfZamorakBoots = warpriestOfZamorakBoots + 1
          elseif warpriestRNG == 6 then
            warpriestOfZamorakCape = warpriestOfZamorakCape + 1
          end
        end
      end
      killCount = killCount + 1
      if zamorakianSpear >= 1 and steamBattlestaff >= 1 and wardOfSubjugation >= 1 and hoodOfSubjugation >= 1 and garbOfSubjugation >= 1 and gownOfSubjugation >= 1 and glovesOfSubjugation >= 1 and bootsOfSubjugation >= 1 and godswordShard1 >= 1 and godswordShard2 >= 1 and godswordShard3 >= 1 and zamorakHilt >= 1 and razuleisTale >= 1 and warpriestOfZamorakHelm >= 1 and warpriestOfZamorakCuirass >= 1 and warpriestOfZamorakGreaves >= 1 and warpriestOfZamorakGauntlets >= 1 and warpriestOfZamorakBoots >= 1 and warpriestOfZamorakCape >= 1 and severedHoof >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        zamorakianSpear = initialZamorakianSpear
        steamBattlestaff = initialSteamBattlestaff
        wardOfSubjugation = initialWardOfSubjugation
        hoodOfSubjugation = initialHoodOfSubjugation
        garbOfSubjugation = initialGarbOfSubjugation
        gownOfSubjugation = initialGownOfSubjugation
        glovesOfSubjugation = initialGlovesOfSubjugation
        bootsOfSubjugation = initialBootsOfSubjugation
        godswordShard1 = initialGodswordShard1
        godswordShard2 = initialGodswordShard2
        godswordShard3 = initialGodswordShard3
        zamorakHilt = initialZamorakHilt
        razuleisTale = initialRazuleisTale
        warpriestOfZamorakHelm = initialWarpriestOfZamorakHelm
        warpriestOfZamorakCuirass = initialWarpriestOfZamorakCuirass
        warpriestOfZamorakGreaves = initialWarpriestOfZamorakGreaves
        warpriestOfZamorakGauntlets = initialWarpriestOfZamorakGauntlets
        warpriestOfZamorakBoots = initialWarpriestOfZamorakBoots
        warpriestOfZamorakCape = initialWarpriestOfZamorakCape
        severedHoof = initialSeveredHoof
      end
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function Legiones(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialAscensionSignetI = tonumber(args.ascensionSignetI)
  local initialAscensionSignetII = tonumber(args.ascensionSignetII)
  local initialAscensionSignetIII = tonumber(args.ascensionSignetIII)
  local initialAscensionSignetIV = tonumber(args.ascensionSignetIV)
  local initialAscensionSignetV = tonumber(args.ascensionSignetV)
  local initialAscensionSignetVI = tonumber(args.ascensionSignetVI)
  local initialCorruptedAscensionSignetI = tonumber(args.corruptedAscensionSignetI)
  local initialCorruptedAscensionSignetII = tonumber(args.corruptedAscensionSignetII)
  local initialCorruptedAscensionSignetIII = tonumber(args.corruptedAscensionSignetIII)
  local initialCorruptedAscensionSignetIV = tonumber(args.corruptedAscensionSignetIV)
  local initialCorruptedAscensionSignetV = tonumber(args.corruptedAscensionSignetV)
  local initialCorruptedAscensionSignetVI = tonumber(args.corruptedAscensionSignetVI)
  local ascensionSignetI = initialAscensionSignetI--Ascension signet I 1/50
  local ascensionSignetII = initialAscensionSignetII--Ascension signet II 1/50
  local ascensionSignetIII = initialAscensionSignetIII--Ascension signet III 1/50
  local ascensionSignetIV = initialAscensionSignetIV--Ascension signet IV 1/50
  local ascensionSignetV = initialAscensionSignetV--Ascension signet V 1/50
  local ascensionSignetVI = initialAscensionSignetVI--Ascension signet VI 1/50
  local corruptedAscensionSignetI = initialCorruptedAscensionSignetI--Corrupted Ascension signet I 1/1000 with a threshold of 1200
  local corruptedAscensionSignetII = initialCorruptedAscensionSignetII--Corrupted Ascension signet II 1/1000 with a threshold of 1200
  local corruptedAscensionSignetIII = initialCorruptedAscensionSignetIII--Corrupted Ascension signet III 1/1000 with a threshold of 1200
  local corruptedAscensionSignetIV = initialCorruptedAscensionSignetIV--Corrupted Ascension signet IV 1/1000 with a threshold of 1200
  local corruptedAscensionSignetV = initialCorruptedAscensionSignetV--Corrupted Ascension signet V 1/1000 with a threshold of 1200
  local corruptedAscensionSignetVI = initialCorruptedAscensionSignetVI--Corrupted Ascension signet VI 1/1000 with a threshold of 1200
  math.randomseed(os.time())
  for i=1,kills do
    if ascensionSignetI == 0 or corruptedAscensionSignetI == 0 then
      local ascensionSignetIRNG = math.random(1, 50)
      if ascensionSignetIRNG == 1 then
        ascensionSignetI = ascensionSignetI + 1
      end
      corruptedAscensionSignetI = corruptedAscensionSignetI + petRNG(1000, 1200, killCount)
    elseif ascensionSignetII == 0 or corruptedAscensionSignetII == 0 then
      local ascensionSignetIIRNG = math.random(1, 50)
      if ascensionSignetIIRNG == 1 then
        ascensionSignetII = ascensionSignetII + 1
      end
      corruptedAscensionSignetII = corruptedAscensionSignetII + petRNG(1000, 1200, killCount)
    elseif ascensionSignetIII == 0 or corruptedAscensionSignetIII == 0 then
      local ascensionSignetIIIRNG = math.random(1, 50)
      if ascensionSignetIIIRNG == 1 then
        ascensionSignetIII = ascensionSignetIII + 1
      end
      corruptedAscensionSignetIII = corruptedAscensionSignetIII + petRNG(1000, 1200, killCount)
    elseif ascensionSignetIV == 0 or corruptedAscensionSignetIV == 0 then
      local ascensionSignetIVRNG = math.random(1, 50)
      if ascensionSignetIVRNG == 1 then
        ascensionSignetIV = ascensionSignetIV + 1
      end
      corruptedAscensionSignetIV = corruptedAscensionSignetIV + petRNG(1000, 1200, killCount)
    elseif ascensionSignetV == 0 or corruptedAscensionSignetV == 0 then
      local ascensionSignetVRNG = math.random(1, 50)
      if ascensionSignetVRNG == 1 then
        ascensionSignetV = ascensionSignetV + 1
      end
      corruptedAscensionSignetV = corruptedAscensionSignetV + petRNG(1000, 1200, killCount)
    elseif ascensionSignetVI == 0 or corruptedAscensionSignetVI == 0 then
      local ascensionSignetVIRNG = math.random(1, 50)
      if ascensionSignetVIRNG == 1 then
        ascensionSignetVI = ascensionSignetVI + 1
      end
      corruptedAscensionSignetVI = corruptedAscensionSignetVI + petRNG(1000, 1200, killCount)
    end
    killCount = killCount + 1
    if ascensionSignetI >= 1 and ascensionSignetII >= 1 and ascensionSignetIII >= 1 and ascensionSignetIV >= 1 and ascensionSignetV >= 1 and ascensionSignetVI >= 1 and corruptedAscensionSignetI >= 1 and corruptedAscensionSignetII >= 1 and corruptedAscensionSignetIII >= 1 and corruptedAscensionSignetIV >= 1 and corruptedAscensionSignetV >= 1 and corruptedAscensionSignetVI >= 1 then
      killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
      ascensionSignetI = initialAscensionSignetI
      ascensionSignetII = initialAscensionSignetII
      ascensionSignetIII = initialAscensionSignetIII
      ascensionSignetIV = initialAscensionSignetIV
      ascensionSignetV = initialAscensionSignetV
      ascensionSignetVI = initialAscensionSignetVI
      corruptedAscensionSignetI = initialCorruptedAscensionSignetI
      corruptedAscensionSignetII = initialCorruptedAscensionSignetII
      corruptedAscensionSignetIII = initialCorruptedAscensionSignetIII
      corruptedAscensionSignetIV = initialCorruptedAscensionSignetIV
      corruptedAscensionSignetV = initialCorruptedAscensionSignetV
      corruptedAscensionSignetVI = initialCorruptedAscensionSignetVI
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function Nex(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialTorvaFullHelm = tonumber(args.torvaFullHelm)
  local initialTorvaPlatebody = tonumber(args.torvaPlatebody)
  local initialTorvaPlatelegs = tonumber(args.torvaPlatelegs)
  local initialTorvaGloves = tonumber(args.torvaGloves)
  local initialTorvaBoots = tonumber(args.torvaBoots)
  local initialZaryteBow = tonumber(args.zaryteBow)
  local initialPernixCowl = tonumber(args.pernixCowl)
  local initialPernixBody = tonumber(args.pernixBody)
  local initialPernixChaps = tonumber(args.pernixChaps)
  local initialPernixGloves = tonumber(args.pernixGloves)
  local initialPernixBoots = tonumber(args.pernixBoots)
  local initialVirtusWand = tonumber(args.virtusWand)
  local initialVirtusBook = tonumber(args.virtusBook)
  local initialVirtusMask = tonumber(args.virtusMask)
  local initialVirtusRobeTop = tonumber(args.virtusRobeTop)
  local initialVirtusRobeLegs = tonumber(args.virtusRobeLegs)
  local initialVirtusGloves = tonumber(args.virtusGloves)
  local initialVirtusBoots = tonumber(args.virtusBoots)
  local initialAncientEmblem = tonumber(args.ancientEmblem)
  local initialNexsFollowers = tonumber(args.nexsFollowers)
  local initialBloodSoakedFeather = tonumber(args.bloodSoakedFeather)
  local torvaFullHelm = initialTorvaFullHelm--Torva full helm 1/128 then 1/3
  local torvaPlatebody = initialTorvaPlatebody--Torva platebody 1/128 then 1/3
  local torvaPlatelegs = initialTorvaPlatelegs--Torva platelegs 1/128 then 1/3
  local torvaGloves = initialTorvaGloves--Torva gloves 1/128 then 1/3
  local torvaBoots = initialTorvaBoots--Torva boots 1/128 then 1/3
  local zaryteBow = initialZaryteBow--Zaryte bow 1/128 then 1/3
  local pernixCowl = initialPernixCowl--Pernix cowl 1/128 then 1/3
  local pernixBody = initialPernixBody--Pernix body 1/128 then 1/3
  local pernixChaps = initialPernixChaps--Pernix chaps 1/128 then 1/3
  local pernixGloves = initialPernixGloves--Pernix gloves 1/128 then 1/3
  local pernixBoots = initialPernixBoots--Pernix boots 1/128 then 1/3
  local virtusWand = initialVirtusWand--Virtus wand 1/128 then 1/3
  local virtusBook = initialVirtusBook--Virtus book 1/128 then 1/3
  local virtusMask = initialVirtusMask--Virtus mask 1/128 then 1/3
  local virtusRobeTop = initialVirtusRobeTop--Virtus robe top 1/128 then 1/3
  local virtusRobeLegs = initialVirtusRobeLegs--Virtus robe legs 1/128 then 1/3
  local virtusGloves = initialVirtusGloves--Virtus gloves 1/128 then 1/3
  local virtusBoots = initialVirtusBoots--Virtus boots 1/128 then 1/3
  local ancientEmblem = initialAncientEmblem--Ancient emblem 1/50
  local nexsFollowers = initialNexsFollowers--Nex's Followers 1/1 with each of the eighteen unique drops
  local bloodSoakedFeather = initialBloodSoakedFeather--Blood-soaked feather 1/2000 with a threshold of 400
  math.randomseed(os.time())
  for i=1,kills do
    local mainTableRNG = math.random(1, 128)
    local ancientEmblemRNG = math.random(1, 50)
    if mainTableRNG == 1 then
      local torvaFullHelmPlatebodyPlatelegsRNG = math.random(1, 3)
      if torvaFullHelmPlatebodyPlatelegsRNG == 1 then
        torvaFullHelm = torvaFullHelm + 1
        nexsFollowers = nexsFollowers + 1
      elseif torvaFullHelmPlatebodyPlatelegsRNG == 2 then
        torvaPlatebody = torvaPlatebody + 1
        nexsFollowers = nexsFollowers + 1
      elseif torvaFullHelmPlatebodyPlatelegsRNG == 3 then
        torvaPlatelegs = torvaPlatelegs + 1
        nexsFollowers = nexsFollowers + 1
      end
    elseif mainTableRNG == 2 then
      local pernixCowlBodyChapsRNG = math.random(1, 3)
      if pernixCowlBodyChapsRNG == 1 then
        pernixCowl = pernixCowl + 1
        nexsFollowers = nexsFollowers + 1
      elseif pernixCowlBodyChapsRNG == 2 then
        pernixBody = pernixBody + 1
        nexsFollowers = nexsFollowers + 1
      elseif pernixCowlBodyChapsRNG == 3 then
        pernixChaps = pernixChaps + 1
        nexsFollowers = nexsFollowers + 1
      end
    elseif mainTableRNG == 3 then
      local virtusMaskRobeTopRobeLegsRNG = math.random(1, 3)
      if virtusMaskRobeTopRobeLegsRNG == 1 then
        virtusMask = virtusMask + 1
        nexsFollowers = nexsFollowers + 1
      elseif virtusMaskRobeTopRobeLegsRNG == 2 then
        virtusRobeTop = virtusRobeTop + 1
        nexsFollowers = nexsFollowers + 1
      elseif virtusMaskRobeTopRobeLegsRNG == 3 then
        virtusRobeLegs = virtusRobeLegs + 1
        nexsFollowers = nexsFollowers + 1
      end
    elseif mainTableRNG == 4 then
      local zaryteBowVirtusWandBookRNG = math.random(1, 3)
      if zaryteBowVirtusWandBookRNG == 1 then
        zaryteBow = zaryteBow + 1
        nexsFollowers = nexsFollowers + 1
      elseif zaryteBowVirtusWandBookRNG == 2 then
        virtusWand = virtusWand + 1
        nexsFollowers = nexsFollowers + 1
      elseif zaryteBowVirtusWandBookRNG == 3 then
        virtusBook = virtusBook + 1
        nexsFollowers = nexsFollowers + 1
      end
    elseif mainTableRNG == 5 then
      local torvaPernixVirtusGlovesRNG = math.random(1, 3)
      if torvaPernixVirtusGlovesRNG == 1 then
        torvaGloves = torvaGloves + 1
        nexsFollowers = nexsFollowers + 1
      elseif torvaPernixVirtusGlovesRNG == 2 then
        pernixGloves = pernixGloves + 1
        nexsFollowers = nexsFollowers + 1
      elseif torvaPernixVirtusGlovesRNG == 3 then
        virtusGloves = virtusGloves + 1
        nexsFollowers = nexsFollowers + 1
      end
    elseif mainTableRNG == 6 then
      local torvaPernixVirtusBootsRNG = math.random(1, 3)
      if torvaPernixVirtusBootsRNG == 1 then
        torvaBoots = torvaBoots + 1
        nexsFollowers = nexsFollowers + 1
      elseif torvaPernixVirtusBootsRNG == 2 then
        pernixBoots = pernixBoots + 1
        nexsFollowers = nexsFollowers + 1
      elseif torvaPernixVirtusBootsRNG == 3 then
        virtusBoots = virtusBoots + 1
        nexsFollowers = nexsFollowers + 1
      end
    end
    if ancientEmblemRNG == 1 then
      ancientEmblem = ancientEmblem + 1
    end
    bloodSoakedFeather = bloodSoakedFeather + petRNG(2000, 400, killCount)
    killCount = killCount + 1
    if torvaFullHelm >= 1 and torvaPlatebody >= 1 and torvaPlatelegs >= 1 and torvaGloves >= 1 and torvaBoots >= 1 and zaryteBow >= 1 and pernixCowl >= 1 and pernixBody >= 1 and pernixChaps >= 1 and pernixGloves >= 1 and pernixBoots >= 1 and virtusWand >= 1 and virtusBook >= 1 and virtusMask >= 1 and virtusRobeTop >= 1 and virtusRobeLegs >= 1 and virtusGloves >= 1 and virtusBoots >= 1 and ancientEmblem >= 1 and nexsFollowers >= 1 and bloodSoakedFeather >= 1 then
      killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
      torvaFullHelm = initialTorvaFullHelm
      torvaPlatebody = initialTorvaPlatebody
      torvaPlatelegs = initialTorvaPlatelegs
      torvaGloves = initialTorvaGloves
      torvaBoots = initialTorvaBoots
      zaryteBow = initialZaryteBow
      pernixCowl = initialPernixCowl
      pernixBody = initialPernixBody
      pernixChaps = initialPernixChaps
      pernixGloves = initialPernixGloves
      pernixBoots = initialPernixBoots
      virtusWand = initialVirtusWand
      virtusBook = initialVirtusBook
      virtusMask = initialVirtusMask
      virtusRobeTop = initialVirtusRobeTop
      virtusRobeLegs = initialVirtusRobeLegs
      virtusGloves = initialVirtusGloves
      virtusBoots = initialVirtusBoots
      ancientEmblem = initialAncientEmblem
      nexsFollowers = initialNexsFollowers
      bloodSoakedFeather = initialBloodSoakedFeather
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function NexAngelOfDeath(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialTeamSize = tonumber(args.teamSize)
  local initialPraesulCodex = tonumber(args.praesulCodex)
  local initialWandOfThePraesul = tonumber(args.wandOfThePraesul)
  local initialImperiumCore = tonumber(args.imperiumCore)
  local initialIntricateChest = tonumber(args.intricateSmokeShroudedChest) + tonumber(args.intricateShadowChest) + tonumber(args.intricateBloodStainedChest) + tonumber(args.intricateIceChest)
  local initialThePraesul = tonumber(args.thePraesul)
  local initialThePromisedGift = tonumber(args.thePromisedGift)
  local initialBloodTentacle = tonumber(args.bloodTentacle)
  local praesulCodex = initialPraesulCodex--Praesul codex 1/250
  local wandOfThePraesul = initialWandOfThePraesul--Wand of the praesul 1/1000 then 1/2 or 1/5000 then 1/2 in groups of more than seven players
  local imperiumCore = initialImperiumCore--Imperium core 1/1000 then 1/2 or 1/5000 then 1/2 in groups of more than seven players
  local intricateChest = initialIntricateChest--Intricate smoke-shrouded chest 1/5000 then 1/4, Intricate shadow chest 1/5000 then 1/4, Intricate blood stained chest 1/5000 then 1/4, Intricate ice chest 1/5000 then 1/4
  local thePraesul = initialThePraesul--The Praesul 1/1
  local thePromisedGift = initialThePromisedGift--The Promised Gift 1/1
  local bloodTentacle = initialBloodTentacle--Blood tentacle 1/3000 with a threshold of 1000
  math.randomseed(os.time())
  for i=1,kills do
    local uniqueTableRNG = 0
    local intricateChestTableRNG = math.random(1, 5000)
    if initialTeamSize <= 7 then
      uniqueTableRNG = math.random(1, 1000)
    else
      uniqueTableRNG = math.random(1, 5000)
    end
    if uniqueTableRNG == 1 then
      if math.random(1, 2) == 1 then
        wandOfThePraesul = wandOfThePraesul + 1
      else
        imperiumCore = imperiumCore + 1
      end
    else
      local praesulCodexRNG = math.random(1, 250)
      if praesulCodexRNG == 1 then
        praesulCodex = praesulCodex + 1
      end
    end
    if intricateChestTableRNG == 1 then
      local intricateChestRNG = math.random(1, 4)
      if intricateChestRNG == 1 then
        intricateChest = intricateChest + 1
      elseif intricateChestRNG == 2 then
        intricateChest = intricateChest + 1
      elseif intricateChestRNG == 3 then
        intricateChest = intricateChest + 1
      elseif intricateChestRNG == 4 then
        intricateChest = intricateChest + 1
      end
    end
    thePraesul = thePraesul + 1
    thePromisedGift = thePromisedGift + 1
    bloodTentacle = bloodTentacle + petRNG(3000, 600, killCount)
    killCount = killCount + 1
    if praesulCodex >= 1 and wandOfThePraesul >= 1 and imperiumCore >= 1 and intricateChest >= 1 and thePraesul >= 1 and thePromisedGift >= 1 and bloodTentacle >= 1 then
      killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
      praesulCodex = initialPraesulCodex
      wandOfThePraesul = initialWandOfThePraesul
      imperiumCore = initialImperiumCore
      intricateChest = initialIntricateChest
      thePraesul = initialThePraesul
      thePromisedGift = initialThePromisedGift
      bloodTentacle = initialBloodTentacle
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function QueenBlackDragon(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialRoyalBoltStabiliser = tonumber(args.royalBoltStabiliser)
  local initialRoyalFrame = tonumber(args.royalFrame)
  local initialRoyalSight = tonumber(args.royalSight)
  local initialRoyalTorsionSpring = tonumber(args.royalTorsionSpring)
  local initialDragonboneUpgradeKit = tonumber(args.dragonboneUpgradeKit)
  local initialDragonKiteshield = tonumber(args.dragonKiteshield)
  local initialDraconicVisage = tonumber(args.draconicVisageQueenBlackDragon)
  local initialDragonkinJournal = tonumber(args.firstDragonkinJournal) + tonumber(args.secondDragonkinJournal) + tonumber(args.thirdDragonkinJournal) + tonumber(args.fourthDragonkinJournal)
  local initialQueenBlackDragonScale = tonumber(args.queenBlackDragonScale)
  local royalBoltStabiliser = initialRoyalBoltStabiliser--Royal bolt stabiliser 5/128
  local royalFrame = initialRoyalFrame--Royal frame 5/128
  local royalSight = initialRoyalSight--Royal sight 5/128
  local royalTorsionSpring = initialRoyalTorsionSpring--Royal torsion spring 5/128
  local dragonboneUpgradeKit = initialDragonboneUpgradeKit--Dragonbone upgrade kit 2/128
  local dragonKiteshield = initialDragonKiteshield--Dragon kiteshield 1/128
  local draconicVisage = initialDraconicVisage--Draconic visage 1/109
  local dragonkinJournal = initialDragonkinJournal--First dragonkin journal 1/1, Second dragonkin journal 1/19, Third dragonkin journal 1/19, Fourth dragonkin journal 1/19
  local queenBlackDragonScale = initialQueenBlackDragonScale--Queen black dragon scale 1/2500 with a threshold of 500
  math.randomseed(os.time())
  for i=1,kills do
    local uniqueTableRNG = math.random(1, 128)
    local draconicVisageRNG = math.random(1, 109)
    local dragonkinJournalRNG = math.random(1, 19)
    if uniqueTableRNG == 1 then
      dragonKiteshield = dragonKiteshield + 1
    elseif uniqueTableRNG >= 2 and uniqueTableRNG <= 3 then
      dragonboneUpgradeKit = dragonboneUpgradeKit + 1
    elseif uniqueTableRNG >= 4 and uniqueTableRNG <= 8 then
      royalBoltStabiliser = royalBoltStabiliser + 1
    elseif uniqueTableRNG >= 9 and uniqueTableRNG <= 13 then
      royalFrame = royalFrame + 1
    elseif uniqueTableRNG >= 14 and uniqueTableRNG <= 18 then
      royalSight = royalSight + 1
    elseif uniqueTableRNG >= 19 and uniqueTableRNG <= 23 then
      royalTorsionSpring = royalTorsionSpring + 1
    end
    if draconicVisageRNG == 1 then
      draconicVisage = draconicVisage + 1
    end
    if dragonkinJournal == 0 then
      dragonkinJournal = dragonkinJournal + 1
    elseif dragonkinJournalRNG == 1 then
      dragonkinJournal = dragonkinJournal + 1
    end
    queenBlackDragonScale = queenBlackDragonScale + petRNG(2500, 500, killCount)
    killCount = killCount + 1
    if royalBoltStabiliser >= 1 and royalFrame >= 1 and royalSight >= 1 and royalTorsionSpring >= 1 and dragonboneUpgradeKit >= 1 and dragonKiteshield >= 1 and draconicVisage >= 1 and dragonkinJournal >= 4 and queenBlackDragonScale >= 1 then
      killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
      royalBoltStabiliser = initialRoyalBoltStabiliser
      royalFrame = initialRoyalFrame
      royalSight = initialRoyalSight
      royalTorsionSpring = initialRoyalTorsionSpring
      dragonboneUpgradeKit = initialDragonboneUpgradeKit
      dragonKiteshield = initialDragonKiteshield
      draconicVisage = initialDraconicVisage
      dragonkinJournal = initialDragonkinJournal
      queenBlackDragonScale = initialQueenBlackDragonScale
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function TheMagister(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialPhylactery = tonumber(args.phylactery)
  local initialGlovesOfPassage = tonumber(args.glovesOfPassage)
  local initialTheMagistersJournal = tonumber(args.theMagistersJournal1) + tonumber(args.theMagistersJournal2) + tonumber(args.theMagistersJournal3) + tonumber(args.theMagistersJournal4) + tonumber(args.theMagistersJournal5)
  local initialSoulFragment = tonumber(args.soulFragment)
  local phylactery = initialPhylactery--Phylactery 1/18
  local glovesOfPassage = initialGlovesOfPassage--Gloves of passage 1/500
  local theMagistersJournal = initialTheMagistersJournal--The Magister's Journal 1 1/10, The Magister's Journal 2 1/10, The Magister's Journal 3 1/10, The Magister's Journal 4 1/10, The Magister's Journal 5 1/10
  local soulFragment = initialSoulFragment--Soul fragment 1/1000 with a threshold of 200
  math.randomseed(os.time())
  for i=1,kills do
    local phylacteryRNG = math.random(1, 18)
    local glovesOfPassageRNG = math.random(1, 500)
    local theMagistersJournalRNG = math.random(1, 10)
    if phylacteryRNG == 1 then
      phylactery = phylactery + 1
    end
    if glovesOfPassageRNG == 1 then
      glovesOfPassage = glovesOfPassage + 1
    end
    if theMagistersJournalRNG == 1 then
      theMagistersJournal = theMagistersJournal + 1
    end
    soulFragment = soulFragment + petRNG(1000, 200, killCount)
    killCount = killCount + 1
    if phylactery >= 1 and glovesOfPassage >=1 and theMagistersJournal >= 5 and soulFragment >= 1 then
      killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
      phylactery = initialPhylactery
      glovesOfPassage = initialGlovesOfPassage
      theMagistersJournal = initialTheMagistersJournal
      soulFragment = initialSoulFragment
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function TwinFuries(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialChallengeMode = tonumber(args.challengeModeTwinFuries)
  local initialReputation = tonumber(args.reputationTwinFuries)
  local initialZamorakianEssence = tonumber(args.zamorakianEssence)
  local initialDormantAnimaCoreHelm = tonumber(args.dormantAnimaCoreHelmTwinFuries)
  local initialDormantAnimaCoreBody = tonumber(args.dormantAnimaCoreBodyTwinFuries)
  local initialDormantAnimaCoreLegs = tonumber(args.dormantAnimaCoreLegsTwinFuries)
  local initialCrestOfZamorak = tonumber(args.crestOfZamorak)
  local initialBladeOfNymora = tonumber(args.bladeOfNymora)
  local initialBladeOfAvaryss = tonumber(args.bladeOfAvaryss)
  local initialNymorasBraid = tonumber(args.nymorasBraid)
  local initialAvaryssBraid = tonumber(args.avaryssBraid)
  local zamorakianEssence = initialZamorakianEssence--Zamorakian essence 1/128 at 0% reputation, subtract 16 from the denominator for every 25% additional reputation
  local dormantAnimaCoreHelm = initialDormantAnimaCoreHelm--Dormant Anima Core helm 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local dormantAnimaCoreBody = initialDormantAnimaCoreBody--Dormant Anima Core body 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local dormantAnimaCoreLegs = initialDormantAnimaCoreLegs--Dormant Anima Core legs 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local crestOfZamorak = initialCrestOfZamorak--Crest of Zamorak 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local bladeOfNymora = initialBladeOfNymora--Blade of Nymora 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local bladeOfAvaryss = initialBladeOfAvaryss--Blade of Avaryss 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local nymorasBraid = initialNymorasBraid--Nymora's braid 1/2000 or 1/1000 in challenge mode with a threshold of 400
  local avaryssBraid = initialAvaryssBraid--Avaryss' braid 1/2000 or 1/1000 in challenge mode with a threshold of 400
  math.randomseed(os.time())
  if initialChallengeMode == 1 then
    local essenceDropRate = math.floor((128 - (initialReputation * 16)) * ((90 - initialReputation * 5) / 100))
    local uniqueTableDropRate = math.floor((512 - (initialReputation * 64)) * ((90 - initialReputation * 5) / 100))
    for i=1,kills do
      local essenseTableRNG = math.random(1, essenceDropRate)
      local uniqueTableRNG = math.random(1, uniqueTableDropRate)
      if essenseTableRNG == 1 then
        zamorakianEssence = zamorakianEssence + 1
      end
      if uniqueTableRNG == 1 then
        dormantAnimaCoreHelm = dormantAnimaCoreHelm + 1
      elseif uniqueTableRNG == 2 then
        dormantAnimaCoreBody = dormantAnimaCoreBody + 1
      elseif uniqueTableRNG == 3 then
        dormantAnimaCoreLegs = dormantAnimaCoreLegs + 1
      elseif uniqueTableRNG == 4 then
        crestOfZamorak = crestOfZamorak + 1
      elseif uniqueTableRNG == 5 then
        bladeOfNymora = bladeOfNymora + 1
      elseif uniqueTableRNG == 6 then
        bladeOfAvaryss = bladeOfAvaryss + 1
      end
      nymorasBraid = nymorasBraid + petRNG(1000, 400, killCount)
      avaryssBraid = avaryssBraid + petRNG(1000, 400, killCount)
      killCount = killCount + 1
      if zamorakianEssence >= 1 and dormantAnimaCoreHelm >= 1 and dormantAnimaCoreBody >= 1 and dormantAnimaCoreLegs >= 1 and crestOfZamorak >= 1 and bladeOfNymora >= 1 and bladeOfAvaryss >= 1 and nymorasBraid >= 1 and avaryssBraid >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        zamorakianEssence = initialZamorakianEssence
        dormantAnimaCoreHelm = initialDormantAnimaCoreHelm
        dormantAnimaCoreBody = initialDormantAnimaCoreBody
        dormantAnimaCoreLegs = initialDormantAnimaCoreLegs
        crestOfZamorak = initialCrestOfZamorak
        bladeOfNymora = initialBladeOfNymora
        bladeOfAvaryss = initialBladeOfAvaryss
        nymorasBraid = initialNymorasBraid
        avaryssBraid = initialAvaryssBraid
      end
    end
  else
    local essenceDropRate = math.floor((128 - (initialReputation * 16)))
    local uniqueTableDropRate = math.floor((512 - (initialReputation * 64)))
    for i=1,kills do
      local essenseTableRNG = math.random(1, essenceDropRate)
      local uniqueTableRNG = math.random(1, uniqueTableDropRate)
      if essenseTableRNG == 1 then
        zamorakianEssence = zamorakianEssence + 1
      end
      if uniqueTableRNG == 1 then
        dormantAnimaCoreHelm = dormantAnimaCoreHelm + 1
      elseif uniqueTableRNG == 2 then
        dormantAnimaCoreBody = dormantAnimaCoreBody + 1
      elseif uniqueTableRNG == 3 then
        dormantAnimaCoreLegs = dormantAnimaCoreLegs + 1
      elseif uniqueTableRNG == 4 then
        crestOfZamorak = crestOfZamorak + 1
      elseif uniqueTableRNG == 5 then
        bladeOfNymora = bladeOfNymora + 1
      elseif uniqueTableRNG == 6 then
        bladeOfAvaryss = bladeOfAvaryss + 1
      end
      nymorasBraid = nymorasBraid + petRNG(2000, 400, killCount)
      avaryssBraid = avaryssBraid + petRNG(2000, 400, killCount)
      killCount = killCount + 1
      if zamorakianEssence >= 1 and dormantAnimaCoreHelm >= 1 and dormantAnimaCoreBody >= 1 and dormantAnimaCoreLegs >= 1 and crestOfZamorak >= 1 and bladeOfNymora >= 1 and bladeOfAvaryss >= 1 and nymorasBraid >= 1 and avaryssBraid >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        zamorakianEssence = initialZamorakianEssence
        dormantAnimaCoreHelm = initialDormantAnimaCoreHelm
        dormantAnimaCoreBody = initialDormantAnimaCoreBody
        dormantAnimaCoreLegs = initialDormantAnimaCoreLegs
        crestOfZamorak = initialCrestOfZamorak
        bladeOfNymora = initialBladeOfNymora
        bladeOfAvaryss = initialBladeOfAvaryss
        nymorasBraid = initialNymorasBraid
        avaryssBraid = initialAvaryssBraid
      end
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function TzHaar(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialFireCape = tonumber(args.fireCape)
  local initialTokHaarKal = tonumber(args.tokHaarKalKet) + tonumber(args.tokHaarKalXil) + tonumber(args.tokHaarKalMej)
  local initialVolcanicShard = tonumber(args.volcanicShard)
  local fireCape = initialFireCape--Fire cape 1/1
  local tokHaarKal = initialTokHaarKal--TokHaar-Kal-Ket 1/1, TokHaar-Kal-Xil 1/1, TokHaar-Kal-Mej 1/1
  local volcanicShard = initialVolcanicShard--Volcanic shard 1/200 with a threshold of 40
  math.randomseed(os.time())
  for i=1,kills do
    tokHaarKal = tokHaarKal + 1
    volcanicShard = volcanicShard + petRNG(200, 40, killCount)
    killCount = killCount + 1
    if tokHaarKal >= 3 and volcanicShard >= 1 then
      killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
      fireCape = initialFireCape
      tokHaarKal = initialTokHaarKal
      volcanicShard = initialVolcanicShard
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function VindictaGorvek(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialChallengeMode = tonumber(args.challengeModeVindictaGorvek)
  local initialReputation = tonumber(args.reputationVindictaGorvek)
  local initialZarosianEssence = tonumber(args.zarosianEssence)
  local initialDormantAnimaCoreHelm = tonumber(args.dormantAnimaCoreHelmVindictaGorvek)
  local initialDormantAnimaCoreBody = tonumber(args.dormantAnimaCoreBodyVindictaGorvek)
  local initialDormantAnimaCoreLegs = tonumber(args.dormantAnimaCoreLegsVindictaGorvek)
  local initialCrestOfZaros = tonumber(args.crestOfZaros)
  local initialDragonRiderLance = tonumber(args.dragonRiderLance)
  local initialImbuedBladeSlice = tonumber(args.imbuedBladeSlice)
  local initialGlimmeringScale = tonumber(args.glimmeringScale)
  local zarosianEssence = initialZarosianEssence--Zarosian essence 1/128 at 0% reputation, subtract 16 from the denominator for every 25% additional reputation
  local dormantAnimaCoreHelm = initialDormantAnimaCoreHelm--Dormant Anima Core helm 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local dormantAnimaCoreBody = initialDormantAnimaCoreBody--Dormant Anima Core body 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local dormantAnimaCoreLegs = initialDormantAnimaCoreLegs--Dormant Anima Core legs 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local crestOfZaros = initialCrestOfZaros--Crest of Zaros 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local dragonRiderLance = initialDragonRiderLance--Dragon Rider lance 1/512 at 0% reputation, subtract 64 from the denominator for every 25% additional reputation
  local imbuedBladeSlice = initialImbuedBladeSlice--Imbued blade slice 1/2000 or 1/1000 in challenge mode with a threshold of 400
  local glimmeringScale = initialGlimmeringScale--Glimmering scale 1/2000 or 1/1000 in challenge mode with a threshold of 400
  math.randomseed(os.time())
  if initialChallengeMode == 1 then
    local essenceDropRate = math.floor((128 - (initialReputation * 16)) * ((90 - initialReputation * 5) / 100))
    local uniqueTableDropRate = math.floor((512 - (initialReputation * 64)) * ((90 - initialReputation * 5) / 100))
    for i=1,kills do
      local essenseTableRNG = math.random(1, essenceDropRate)
      local uniqueTableRNG = math.random(1, uniqueTableDropRate)
      if essenseTableRNG == 1 then
        zarosianEssence = zarosianEssence + 1
      end
      if uniqueTableRNG == 1 then
        dormantAnimaCoreHelm = dormantAnimaCoreHelm + 1
      elseif uniqueTableRNG == 2 then
        dormantAnimaCoreBody = dormantAnimaCoreBody + 1
      elseif uniqueTableRNG == 3 then
        dormantAnimaCoreLegs = dormantAnimaCoreLegs + 1
      elseif uniqueTableRNG == 4 then
        crestOfZaros = crestOfZaros + 1
      elseif uniqueTableRNG == 5 then
        dragonRiderLance = dragonRiderLance + 1
      end
      imbuedBladeSlice = imbuedBladeSlice + petRNG(1000, 400, killCount)
      glimmeringScale = glimmeringScale + petRNG(1000, 400, killCount)
      killCount = killCount + 1
      if zarosianEssence >= 1 and dormantAnimaCoreHelm >= 1 and dormantAnimaCoreBody >= 1 and dormantAnimaCoreLegs >= 1 and crestOfZaros >= 1 and dragonRiderLance >= 1 and imbuedBladeSlice >= 1 and glimmeringScale >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        zarosianEssence = initialZarosianEssence
        dormantAnimaCoreHelm = initialDormantAnimaCoreHelm
        dormantAnimaCoreBody = initialDormantAnimaCoreBody
        dormantAnimaCoreLegs = initialDormantAnimaCoreLegs
        crestOfZaros = initialCrestOfZaros
        dragonRiderLance = initialDragonRiderLance
        imbuedBladeSlice = initialImbuedBladeSlice
        glimmeringScale = initialGlimmeringScale
      end
    end
  else
    local essenceDropRate = math.floor((128 - (initialReputation * 16)))
    local uniqueTableDropRate = math.floor((512 - (initialReputation * 64)))
    for i=1,kills do
      local essenseTableRNG = math.random(1, essenceDropRate)
      local uniqueTableRNG = math.random(1, uniqueTableDropRate)
      if essenseTableRNG == 1 then
        zarosianEssence = zarosianEssence + 1
      end
      if uniqueTableRNG == 1 then
        dormantAnimaCoreHelm = dormantAnimaCoreHelm + 1
      elseif uniqueTableRNG == 2 then
        dormantAnimaCoreBody = dormantAnimaCoreBody + 1
      elseif uniqueTableRNG == 3 then
        dormantAnimaCoreLegs = dormantAnimaCoreLegs + 1
      elseif uniqueTableRNG == 4 then
        crestOfZaros = crestOfZaros + 1
      elseif uniqueTableRNG == 5 then
        dragonRiderLance = dragonRiderLance + 1
      end
      imbuedBladeSlice = imbuedBladeSlice + petRNG(2000, 400, killCount)
      glimmeringScale = glimmeringScale + petRNG(2000, 400, killCount)
      killCount = killCount + 1
      if zarosianEssence >= 1 and dormantAnimaCoreHelm >= 1 and dormantAnimaCoreBody >= 1 and dormantAnimaCoreLegs >= 1 and crestOfZaros >= 1 and dragonRiderLance >= 1 and imbuedBladeSlice >= 1 and glimmeringScale >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        zarosianEssence = initialZarosianEssence
        dormantAnimaCoreHelm = initialDormantAnimaCoreHelm
        dormantAnimaCoreBody = initialDormantAnimaCoreBody
        dormantAnimaCoreLegs = initialDormantAnimaCoreLegs
        crestOfZaros = initialCrestOfZaros
        dragonRiderLance = initialDragonRiderLance
        imbuedBladeSlice = initialImbuedBladeSlice
        glimmeringScale = initialGlimmeringScale
      end
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

function Vorago(args)
  local kills = 1000000
  local initialKillCount = tonumber(args.killCount)
  local killCount = initialKillCount
  local startKillCount = 0
  local endKillCount = 0
  local leastKills = kills
  local mostKills = 0
  local completionCount = 0
  local initialHardMode = tonumber(args.hardModeVorago)
  local initialDropsPerKill = tonumber(args.dropsPerKill)
  local initialAncientSummoningStoneReroll = tonumber(args.ancientSummoningStoneReroll)
  local initialTectonicEnergy = tonumber(args.tectonicEnergy) + 1
  local initialSeismicWand = tonumber(args.seismicWand)
  local initialSeismicSingularity = tonumber(args.seismicSingularity)
  local initialMaulOfOmens = tonumber(args.maulOfOmens)
  local initialOmensHelm = tonumber(args.omensHelm)
  local initialOmensTorso = tonumber(args.omensTorso)
  local initialOmensLegs = tonumber(args.omensLegs)
  local initialOmensGloves = tonumber(args.omensGloves)
  local initialOmensFeet = tonumber(args.omensFeet)
  local initialAncientSummoningStone = tonumber(args.ancientSummoningStone)
  local initialAncientArtefact = tonumber(args.ancientArtefact)
  local tectonicEnergy = initialTectonicEnergy--Tectonic energy 4/5
  local seismicWand = initialSeismicWand--Seismic wand 1/200 then 1/2 or 1/100 then 1/2 in hard mode
  local seismicSingularity = initialSeismicSingularity--Seismic singularity 1/200 then 1/2 or 1/100 then 1/2 in hard mode
  local maulOfOmens = initialMaulOfOmens--Maul of omens 1/1 when mauled in hard mode during Team Split week
  local omensHelm = initialOmensHelm--Omens helm 1/1 when mauled in hard mode during Scopulus week
  local omensTorso = initialOmensTorso--Omens torso 1/1 when mauled in hard mode during Ceiling Collapse week
  local omensLegs = initialOmensLegs--Omens legs 1/1 when mauled in hard mode during Vitalis week
  local omensGloves = initialOmensGloves--Omens gloves 1/1 when mauled in hard mode during The End week
  local omensFeet = initialOmensFeet--Omens feet 1/1 when mauled in hard mode during Green Bomb week
  local ancientSummoningStone = initialAncientSummoningStone--Ancient summoning stone 1/5000 or 1/2500 in hard mode with a threshold of 1000
  local ancientArtefact = initialAncientArtefact--Ancient artefact 1/100 requring every part of the Outfit of Omens unlocked
  math.randomseed(os.time())
  if maulOfOmens == 0 or omensHelm == 0 or omensTorso == 0 or omensLegs == 0 or omensGloves == 0 or omensFeet == 0 then
    return "<strong>The Outfit of Omens must be unlocked to complete this boss collection log.</strong>"
  elseif initialHardMode == 1 then
    for i=1,kills do
      local uniqueObtained = 0
      for i=1,5 do
        if i <= initialDropsPerKill then
          local tectonicEnergyRNG = math.random(1, 5)
          if tectonicEnergyRNG >= 1 and tectonicEnergyRNG <= 4 then
            tectonicEnergy = tectonicEnergy + 2
          end
          if uniqueObtained == 0 then
            local uniqueTableRNG = math.random(1, 100)
            if uniqueTableRNG == 1 then
              if math.random(1, 2) == 1 then
                seismicWand = seismicWand + 1
                uniqueObtained = uniqueObtained + 1
              else
                seismicSingularity = seismicSingularity + 1
                uniqueObtained = uniqueObtained + 1
              end
            end
          end
          local ancientArtefactRNG = math.random(1, 100)
          if ancientArtefactRNG == 1 then
            ancientArtefact = ancientArtefact + 1
          end
        end
        if initialAncientSummoningStoneReroll == 1 then
          ancientSummoningStone = ancientSummoningStone + petRNG(2500, 1000, killCount)
        elseif i <= initialDropsPerKill then
          ancientSummoningStone = ancientSummoningStone + petRNG(2500, 1000, killCount)
        end
      end
      killCount = killCount + 1
      if tectonicEnergy >= 1 and seismicWand >= 1 and seismicSingularity >= 1 and ancientSummoningStone >= 1 and ancientArtefact >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        tectonicEnergy = initialTectonicEnergy
        seismicWand = initialSeismicWand
        seismicSingularity = initialSeismicSingularity
        ancientSummoningStone = initialAncientSummoningStone
        ancientArtefact = initialAncientArtefact
      end
    end
  elseif ancientArtefact == 0 then
    return "<strong>The Outfit of Omens and Bombi must be unlocked to complete this boss collection log in normal mode.</strong>"
  else
    for i=1,kills do
      local uniqueObtained = 0
      for i=1,5 do
        if i <= initialDropsPerKill then
          local tectonicEnergyRNG = math.random(1, 5)
          if tectonicEnergyRNG >= 1 and tectonicEnergyRNG <= 4 then
            tectonicEnergy = tectonicEnergy + 2
          end
          if uniqueObtained == 0 then
            local uniqueTableRNG = math.random(1, 200)
            if uniqueTableRNG == 1 then
              if math.random(1, 2) == 1 then
                seismicWand = seismicWand + 1
                uniqueObtained = uniqueObtained + 1
              else
                seismicSingularity = seismicSingularity + 1
                uniqueObtained = uniqueObtained + 1
              end
            end
          end
        end
        if initialAncientSummoningStoneReroll == 1 then
          ancientSummoningStone = ancientSummoningStone + petRNG(5000, 1000, killCount)
        elseif i <= initialDropsPerKill then
          ancientSummoningStone = ancientSummoningStone + petRNG(5000, 1000, killCount)
        end
      end
      killCount = killCount + 1
      if tectonicEnergy >= 1 and seismicWand >= 1 and seismicSingularity >= 1 and ancientSummoningStone >= 1 and ancientArtefact >= 1 then
        killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount = update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
        tectonicEnergy = initialTectonicEnergy
        seismicWand = initialSeismicWand
        seismicSingularity = initialSeismicSingularity
        ancientSummoningStone = initialAncientSummoningStone
        ancientArtefact = initialAncientArtefact
      end
    end
  end
  local averageKills = kills / completionCount
  return results(kills, averageKills, leastKills, mostKills)
end

-- function tableToString(t)
--   local key
--   local value
--   local result
--
--   result = ''
--
--   for key,value in pairs(t) do
--     if (tonumber(key) ~= nil) then
--       result = result .. ':table[' .. key .. '] is ' .. value .. '\n'
--     else
--       result = result .. ':table[\'' .. key .. '\'] is ' .. value .. '\n'
--     end
--   end
--   return result
-- end

function petRNG(petDropRate, petThreshold, killCount)
  local pet = 0
  local petRNG = math.random(1, petDropRate)
  if petRNG <= math.min(math.floor(killCount / petThreshold) + 1, 10) then
    pet = pet + 1
  end
  return pet
end

function update(i, initialKillCount, killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount)
  completionCount = completionCount + 1
  endKillCount = i
  local totalKills = endKillCount - startKillCount
  if totalKills > mostKills then
    mostKills = totalKills
  end
  if totalKills < leastKills then
    leastKills = totalKills
  end
  killCount = initialKillCount
  startKillCount = i
  return killCount, startKillCount, endKillCount, leastKills, mostKills, completionCount
end

function results(kills, averageKills, leastKills, mostKills)
  local s = "<p><strong>" .. string.format("%.0f", kills) .. "</strong> bosses died on a click of a button!<br>The selected boss collection log was completed in <strong>" .. string.format("%.0f", averageKills) .. "</strong> kill(s) on average, across a sample size of <strong>" .. string.format("%.0f", kills) .. "</strong> boss kills.<br>The least amount of kill(s) it took to complete the selected boss collection log was <strong>" .. string.format("%.0f", leastKills) .. "</strong> kill(s).<br>The most amount of kill(s) it took to complete the selected boss collection log was <strong>" .. string.format("%.0f", mostKills) .. "</strong> kill(s).</p>"
  return s
end

-- function benchmark(startTime, endTime)
--   local s = "<strong>Start time: " .. string.format("%.0f", startTime) .. "<br>End time: " .. string.format("%.0f", endTime) .. "</strong>"
--   return s
-- end

return p