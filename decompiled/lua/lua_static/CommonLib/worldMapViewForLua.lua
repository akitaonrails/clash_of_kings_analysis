_tile_width = 256
_tile_height = 128

local R = tostring

local LuaTileTable = 
{
	[R(WorldCityType.KingdomMiracle)] = {
		TileCreateFiles = {"game.KingdomMiracle.KingdomMiracleTile"},
		TileCreateFunc = function (cityIndex) return KingdomMiracleTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.KingdomMiracle.KingdomMiracle"},
		AddUnderNodeFunc = function(cityIndex) return createKingdomMiracleCity(cityIndex) end,
	},

	[R(WorldCityType.KingdomAttBuilding)] = {
		TileCreateFiles = {"game.KingdomMiracle.KingdomBuildingTile"},
		TileCreateFunc = function (cityIndex) return KingdomBuildingTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.KingdomMiracle.KingdomBuilding"},
		AddUnderNodeFunc = function(cityIndex) return createKingdomBuildingCity(cityIndex) end,
	},

	[R(WorldCityType.KingdomDefBuilding)] = {
		TileCreateFiles = {"game.KingdomMiracle.KingdomBuildingTile"},
		TileCreateFunc = function (cityIndex) return KingdomBuildingTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.KingdomMiracle.KingdomBuilding"},
		AddUnderNodeFunc = function(cityIndex) return createKingdomBuildingCity(cityIndex) end,
	},

	[R(WorldCityType.NeutralLand_Resource)] = {
		TileCreateFiles = {"game.NeutralLand.NeutralResourceTilePopup"},
		TileCreateFunc = function (cityIndex) return NeutralResourceTilePopup:create(cityIndex) end,
		UnderNodeAddFiles = {"game.NeutralLand.NeutralResourceTile"},
		AddUnderNodeFunc = function(cityIndex) return createNeutralResourceTileCity(cityIndex) end,
	},

	[R(WorldCityType.NeutralLand_Tower)] = {
		TileCreateFiles = {"game.NeutralLand.NeutralTowerTilePopup"},
		TileCreateFunc = function (cityIndex) return NeutralTowerTilePopup:create(cityIndex) end,
		UnderNodeAddFiles = {"game.NeutralLand.NeutralTowerTile"},
		AddUnderNodeFunc = function(cityIndex) return createNeutralTowerTileCity(cityIndex) end,
	},

	[R(WorldCityType.DEFENSOR)] = {
		TileCreateFiles = {"game.protector.ProtectorTile"},
		TileCreateFunc = function (cityIndex) return ProtectorTile.create(cityIndex) end,
		UnderNodeAddFiles = {"game.protector.ProtectorWorldItems"},
		AddUnderNodeFunc = function(cityIndex) return createDefensorTileCity(cityIndex) end,
	},

	[R(WorldCityType.NewResourceBattleTile)] = {
		TileCreateFiles = {"game.resBattleNew.NewResBattleTile"},
		TileCreateFunc = function (cityIndex) return NewResBattleTile.create(cityIndex) end,
		UnderNodeAddFiles = {"game.resBattleNew.NewResBattleAddUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			return addNewResBattleUnders(cityIndex)
		end ,
	},

	[R(WorldCityType.Civilization_castle)] = {
		TileCreateFiles = {"game.CivFortress.CivFortressWorldTile"},
		TileCreateFunc = function (cityIndex) return CivFortressWorldTile.create(cityIndex) end,
		UnderNodeAddFiles = {"game.CivFortress.CivFortressAddUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			return addCivFortressUnders(cityIndex)
		end ,
	},

	[R(WorldCityType.city_barracks)] = {
		TileCreateFiles = {"game.CivFortress.CivBarracksWorldTile"},
		TileCreateFunc = function (cityIndex) return CivBarracksWorldTile.create(cityIndex) end,
		UnderNodeAddFiles = {"game.CivFortress.CivBarracksAddUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			return addCivBarracksUnders(cityIndex)
		end ,
	},

	[R(WorldCityType.tile_civi_miracle)] = {	
		TileCreateFiles = {"game.allianceTerritory.civiMiracle.CiviMiracleTile"},
		TileCreateFunc = function (cityIndex) return CiviMiracleTile.create(cityIndex) end,
		UnderNodeAddFiles = {"game.allianceTerritory.civiMiracle.CiviMiracleAddUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			return addCiviMiracleUnders(cityIndex)
		end ,
	},

	[R(WorldCityType.crossthrone_blessing_tower)] = {
		TileCreateFiles = {"game.crossThrone.CrossThroneTowerTile"},
		TileCreateFunc = function (cityIndex) return CrossThroneTowerTile.create(cityIndex) end,
		UnderNodeAddFiles = {"game.crossThrone.CrossThroneTowerAddUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			return addCrossThroneTowerUnders(cityIndex)
		end ,
	},

	[R(WorldCityType.crossthrone_curse_tower)] = {
		TileCreateFiles = {"game.crossThrone.CrossThroneTowerTile"},
		TileCreateFunc = function (cityIndex) return CrossThroneTowerTile.create(cityIndex) end,
		UnderNodeAddFiles = {"game.crossThrone.CrossThroneTowerAddUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			return addCrossThroneTowerUnders(cityIndex)
		end ,
	},

	[R(WorldCityType.SNK_Portal)] = {
		TileCreateFiles = {"game.SNK.SNKPortalWorldTile"},
		TileCreateFunc = function (cityIndex) return SNKPortalWorldTile.create(cityIndex) end,
		UnderNodeAddFiles = {"game.SNK.SNKPortalAddUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			return addSNKPortalUnders(cityIndex)
		end ,
	},

	-- [R(WorldCityType.void_portal)] = {
	-- 	TileCreateFiles = {"game.VoidBattlefield.VoidBattlefieldPortalTile"},
	-- 	TileCreateFunc = function (cityIndex) return VoidBattlefieldPortalTile:create(cityIndex) end,
	-- 	UnderNodeAddFiles = {"game.VoidBattlefield.VoidBattlefieldPortalAddUnders"},
	-- 	AddUnderNodeFunc = function ( cityIndex )
	-- 		return addVoidBattlefieldPortalUnders(cityIndex)
	-- 	end ,
	-- },
    -- [R(WorldCityType.void_throne)] = {
    --     UnderNodeAddFiles = {"game.VoidBattlefield.VoidBattlefieldThroneAddUnders"},
    --     AddUnderNodeFunc = function(cityIndex) return createVoidThroneTileCity(cityIndex) end,
    -- },

    [R(WorldCityType.SakuraTree)] = {
		TileCreateFiles = {"game.activity.SakuraTree.SakuraTreeWorldTile"},
		TileCreateFunc = function (cityIndex) return SakuraTreeWorldTile: create(cityIndex) end,
		UnderNodeAddFiles = {"game.activity.SakuraTree.SakuraTreeAddUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			return addSakuraTreeUnders(cityIndex)
		end ,
	},

	[R(WorldCityType.DonateSoldire)] = {
		TileCreateFiles = {"game.activity.CallOfSoldiresAct.COSDoanteSoldireTowerTile"},
		TileCreateFunc = function (cityIndex) return COSDoanteSoldireTowerTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.activity.CallOfSoldiresAct.COSDoanteSoldireTowerUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			return addCOSDoanteSoldireTowerUnders(cityIndex)
		end ,
	},

	[R(WorldCityType.expedition_super_mine)] = {
		TileCreateFiles = {"game.fortress.superMine.ExpeditionSuperMineTile"},
		TileCreateFunc = function (cityIndex) return ExpeditionSuperMineTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.fortress.superMine.ExpeditionSuperMineAddUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			return addExpeditionSuperMineAddUnders(cityIndex)
		end ,
	},

	[R(WorldCityType.expedition_super_mine_sub)] = {
		TileCreateFiles = {"game.fortress.superMine.ExpeditionSuperMineTile"},
		TileCreateFunc = function (cityIndex) return ExpeditionSuperMineTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.fortress.superMine.ExpeditionSuperMineAddUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			return addExpeditionSuperMineAddUnders(cityIndex)
		end ,
	},

	[R(WorldCityType.nationalwar_buff_building)] = {
		TileCreateFiles = {"game.NationalWar.NationalWarTowerTilePopup"},
		TileCreateFunc = function (cityIndex) return NationalWarTowerTilePopup:create(cityIndex) end,
		UnderNodeAddFiles = {"game.NationalWar.NationalWarTowerTile"},
		AddUnderNodeFunc = function(cityIndex) return createNationalWarTowerTileCity(cityIndex) end,
	},

	[R(WorldCityType.nationalwar_mine)] = {
		TileCreateFiles = {"game.NationalWar.NationalWarResourcePopView"},
		TileCreateFunc = function (cityIndex) return NationalWarResourcePopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.NationalWar.NationalWarResourceTile"},
		AddUnderNodeFunc = function(cityIndex) return createNationalWarResourceTileCity(cityIndex) end,
	},

	[R(WorldCityType.nationalwar_boss)] = {
        UnderNodeAddFiles = {"game.NationalWar.WorldBoss.WorldBossAddUnders"},
        AddUnderNodeFunc = function(cityIndex) return addWorldBossUnders(cityIndex) end,
	},

    [R(WorldCityType.hero_maintheme_scout)] = {
		TileCreateFiles = {"game.FestivalActivities.Favorability.ScoutTile"},
		TileCreateFunc = function (cityIndex) return ScoutTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.FestivalActivities.Favorability.ScoutAddUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			return addScoutAddUnders(cityIndex)
		end ,
	},

	[R(WorldCityType.hero_maintheme_resource)] = {
		TileCreateFiles = {"game.FestivalActivities.Favorability.ResourceTile"},
		TileCreateFunc = function (cityIndex) return ResourceTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.FestivalActivities.Favorability.ResourceAddUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			return addResourceAddUnders(cityIndex)
		end
	},

	[R(WorldCityType.kingdomTransPortal)] = {
		TileCreateFiles = {"game.FestivalActivities.kingdomTrans.KingdomTransPortalTile"},
		TileCreateFunc = function (cityIndex) return KingdomTransPortalTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.FestivalActivities.kingdomTrans.KingdomTransPortalUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			return addKingdomTransPortalUnders(cityIndex)
		end ,
	},

	[R(WorldCityType.kingdomTransBarracks)] = {
		TileCreateFiles = {"game.FestivalActivities.kingdomTrans.KingdomTransBarracksTile"},
		TileCreateFunc = function (cityIndex) return KingdomTransBarracksTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.FestivalActivities.kingdomTrans.KingdomTransBarracksUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			return addKingdomTransBarracksUnders(cityIndex)
		end ,
	},
	
	[R(WorldCityType.SuperCampsiteRally)] = {
		TileCreateFiles = {"game.Battlefield.SuperCampsiteRallyTilePanel"},
		TileCreateFunc = function (cityIndex) return SuperCampsiteRallyTilePanel:create(cityIndex) end,
		UnderNodeAddFiles = {"game.Battlefield.SuperCampsiteRallyUnderNode"},
		AddUnderNodeFunc = function ( cityIndex )
			return AddSuperCampsiteRallyUnderNode(cityIndex)
		end ,
	},

	[R(WorldCityType.giftWarBox)] = {
		TileCreateFiles = {"game.FestivalActivities.FiveAnniversary.FestivalActGiftWarBoxPopView"},
		TileCreateFunc = function (cityIndex) 
			local controller =  require("game.FestivalActivities.FiveAnniversary.FestivalActGiftWarNodeCtr").getInstance()		     
			controller:popMapGiftWarPopView(cityIndex)	
			return nil
		end,
		UnderNodeAddFiles = {"game.FestivalActivities.FiveAnniversary.FestivalActGiftWarBoxUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			--CCLoadSprite:call("loadDynamicResourceByName", "giftWar_face")
			CCLoadSprite:call("loadDynamicResourceByName", "giftWar_cat_face")
			return addFestivalActGiftWarBoxUnders(cityIndex,"57423")
		end
	},

	[R(WorldCityType.balloonWarBox)] = {
		TileCreateFiles = {"game.FestivalActivities.FiveAnniversary.FestivalActBallloonWarTile"},
		TileCreateFunc = function (cityIndex)
			local controller =  require("game.FestivalActivities.FiveAnniversary.FestivalActBalloonWarNodeCtr").getInstance()		     
		    controller:popMapBalloonWarPopView(cityIndex)	  		 
		end,
		UnderNodeAddFiles = {"game.FestivalActivities.FiveAnniversary.FestivalActBalloonWarBoxUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			return addFestivalActBalloonWarBoxUnders(cityIndex)
		end
	},

	[R(WorldCityType.nationalwar_spring)] = {
		UnderNodeAddFiles = {"game.NationalWar.NationalWarHospitalTile"},
		AddUnderNodeFunc = function(cityIndex) return createNationalWarHospitalTile(cityIndex) end,
	},

	[R(WorldCityType.treasureMap)] = {
		TileCreateFiles = {"game.FestivalActivities.TreasureMap.TreasureMapActDigTile"},
		TileCreateFunc = function (cityIndex) return TreasureMapActDigTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.FestivalActivities.TreasureMap.TreasureMapActMapUnders"},
		AddUnderNodeFunc = function ( cityIndex )
		     return addTreasureMapActMapUnders(cityIndex)       
		end ,
	},

    [R(WorldCityType.treasureMap_special)] = {
        TileCreateFiles = {"game.FestivalActivities.TreasureMap.TreasureMapActDigTile"},
        TileCreateFunc = function (cityIndex) return TreasureMapActDigTile:create(cityIndex) end,
        UnderNodeAddFiles = {"game.FestivalActivities.TreasureMap.TreasureMapActMapUnders"},
        AddUnderNodeFunc = function ( cityIndex )
              return addTreasureMapActMapUnders(cityIndex)
        end ,
    },

	[R(WorldCityType.nationalwar_statue)] = {
		TileCreateFiles = {"game.NationalWar.NationalWarStatuePopup"},
		TileCreateFunc = function (cityIndex) return NationalWarStatuePopup:create(cityIndex) end,
		UnderNodeAddFiles = {"game.NationalWar.NationalWarStatueTile"},
		AddUnderNodeFunc = function(cityIndex) return createNationalWarStatueTile(cityIndex) end,
	},

	[R(WorldCityType.dark_civilization)] = {
		--暗黑名城
		TileCreateFiles = {"game.darkCivilization.DarkCivilizationTile"},
		TileCreateFunc = function (cityIndex) return DarkCivilizationTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.darkCivilization.DarkCivilizationUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			return addDarkCivilizationUnders(cityIndex)       
		end ,
	},

	[R(WorldCityType.WORLD_CUP_CLASH_CIVILIZATION)] = {
		TileCreateFiles = {"game.NewWorld.NewWorldFactionTile"},
		TileCreateFunc = function (cityIndex) 
			return Drequire("game.NewWorld.NewWorldFactionTile"):create(cityIndex)
		end,
		UnderNodeAddFiles = {"game.NewWorld.NewWorldFactionUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			return Drequire("game.NewWorld.NewWorldFactionUnders").addNewWorldFactionUnders(cityIndex)       
		end ,
	},

	[R(WorldCityType.FACTION_CLASH_ORE_ATK)] = {
		UnderNodeAddFiles = {"game.NewWorld.ore.FactionOreUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			return Drequire("game.NewWorld.ore.FactionOreUnders").addFactionOreUnders(cityIndex)       
		end ,
	},

	[R(WorldCityType.FACTION_CLASH_ORE_DEF)] = {
		UnderNodeAddFiles = {"game.NewWorld.ore.FactionOreUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			return Drequire("game.NewWorld.ore.FactionOreUnders").addFactionOreUnders(cityIndex)       
		end ,
	},

	[R(WorldCityType.station)] = {
		TileCreateFiles = {"game.commercialDarts.StationTile"},
		TileCreateFunc = function (cityIndex) return StationTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.commercialDarts.StationAddUnders"},
		AddUnderNodeFunc = function(cityIndex) return addStationAddUnders(cityIndex) end,
	},

	[R(WorldCityType.commercial_camel)] = {
		TileCreateFiles = {"game.commercialDarts.CamelTile"},
		TileCreateFunc = function (cityIndex) return CamelTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.commercialDarts.CamelAddUnders"},
		AddUnderNodeFunc = function(cityIndex) return addCamelAddUnders(cityIndex) end,
	},

	[R(WorldCityType.gift_box)] = {
		TileCreateFiles = {"game.FestivalActivities.FiveAnniversary.FestivalActGiftWarBoxPopView"},
		TileCreateFunc = function (cityIndex) 
		local controller =  require("game.FestivalActivities.FestivalActGiftBoxCtr").getInstance()		     
		  controller:popMapGiftBoxUnderPopView(cityIndex)		  
		  return nil
		end,
		UnderNodeAddFiles = {"game.FestivalActivities.FiveAnniversary.FestivalActGiftWarBoxUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			CCLoadSprite:call("loadDynamicResourceByName", "giftBox_face")
			return addFestivalActGiftWarBoxUnders(cityIndex,"57494", WorldCityType.gift_box)
		end
	},

	[R(WorldCityType.GRANARY)] = {
		-- 开仓放粮
		TileCreateFiles = {"game.OpenGranary.OpenGranaryTile"},
		TileCreateFunc = function (cityIndex) return OpenGranaryTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.OpenGranary.OpenGranaryAddUnders"},
		AddUnderNodeFunc = function(cityIndex) return addGranaryAddUnders(cityIndex) end,
	},

	[R(WorldCityType.barracks_new)] = {
		--世界杯新兵营
		TileCreateFiles = {"game.dragonWorldCup.BarrackTile"},
		TileCreateFunc = function (cityIndex) return BarrackTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.dragonWorldCup.BarrackAddUnders"},
		AddUnderNodeFunc = function(cityIndex) return addBarrackAddUnders(cityIndex) end,
	},

	[R(WorldCityType.craft_building)] = {
		--世界争霸建筑
		TileCreateFiles = {"game.worldCraft.battle.CraftBuildingTile"},
		TileCreateFunc = function (cityIndex) return CraftBuildingTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.worldCraft.battle.CraftBuildingAddUnder"},
		AddUnderNodeFunc = function(cityIndex) return addCraftBuildingAddUnder(cityIndex) end,
	},

	[R(WorldCityType.craft_boss)] = {
		--世界争霸神兽
		UnderNodeAddFiles = {"game.worldCraft.boss.BossAddUnders"},
        AddUnderNodeFunc = function(cityIndex) return addBossUnders(cityIndex) end,
	},

	[R(WorldCityType.craft_duel)] = {
		--世界争霸决斗塔
		TileCreateFiles = {"game.worldCraft.duel.DuelTile"},
		TileCreateFunc = function (cityIndex) return DuelTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.worldCraft.duel.DuelAddUnder"},
        AddUnderNodeFunc = function(cityIndex) return addDuelUnder(cityIndex) end,
	},

	[R(WorldCityType.ROMANCE_IN_SKY)] = {
		TileCreateFiles = {"game.FestivalActivities.FiveAnniversary.FestivalActGiftWarBoxPopView"},
		TileCreateFunc = function (cityIndex) 
		local controller =  require("game.FestivalActivities.FestivalActivitiesRomanceInSkyCtr").getInstance()		     
		  controller:popMapGiftBoxUnderPopView(cityIndex)		  
		  return nil
		end,
		UnderNodeAddFiles = {"game.FestivalActivities.FiveAnniversary.FestivalActGiftWarBoxUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			CCLoadSprite:call("loadDynamicResourceByName", "giftBox_face")
			return addFestivalActGiftWarBoxUnders(cityIndex,"57541", WorldCityType.ROMANCE_IN_SKY)
		end
	},

    [R(WorldCityType.tile_shelter)] = {
        TileCreateFiles = {"game.allianceTerritory.Shelter.TerrioryShelterPopView"},
        TileCreateFunc = function (cityIndex) return TerrioryShelterPopView.create(cityIndex) end,
        UnderNodeAddFiles = {"game.allianceTerritory.Shelter.TerrioryShelterTile"},
        AddUnderNodeFunc = function ( cityIndex )
            return addTerrioryShelterTile(cityIndex)
        end ,
    },

    [R(WorldCityType.tile_statue)] = {
        TileCreateFiles = {"game.allianceTerritory.Statue.TerrioryStatuePopView"},
        TileCreateFunc = function (cityIndex) return TerrioryStatuePopView.create(cityIndex) end,
        UnderNodeAddFiles = {"game.allianceTerritory.Statue.TerrioryStatueTile"},
        AddUnderNodeFunc = function ( cityIndex )
        return addTerrioryStatueTile(cityIndex)
        end ,
    },
	[R(WorldCityType.TERRITORY_DINNER_TABLE)] = {
        TileCreateFiles = {"game.activity.NewYearDinner.TerrioryDinnerPopView"},
        TileCreateFunc = function (cityIndex) return PopTerritoryDinnerPopView(cityIndex) end,
        UnderNodeAddFiles = {"game.activity.NewYearDinner.TerrioryDinnerTile"},
        AddUnderNodeFunc = function ( cityIndex )
        	return AddTerrioryDinnerTile(cityIndex)
        end ,
    },

    [R(WorldCityType.ERA_STAGE)] = {
		-- 纪元建筑
		TileCreateFiles = {"game.Epoch.EpochTile"},
		TileCreateFunc = function (cityIndex) return EpochTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.Epoch.EpochAddUnders"},
		AddUnderNodeFunc = function(cityIndex) return addEpochAddUnders(cityIndex) end,
	},

	[R(WorldCityType.world_cup_crystal)] = {
        UnderNodeAddFiles = {"game.dragonWorldCup.S4.WorldCupS4AddUnders"},
        AddUnderNodeFunc = function(cityIndex) return addWorldCupS4Unders(cityIndex) end,
	},

	[R(WorldCityType.world_cup_armory)] = {
        UnderNodeAddFiles = {"game.dragonWorldCup.S4.WorldCupS4AddUnders"},
        AddUnderNodeFunc = function(cityIndex) return addWorldCupS4Unders(cityIndex) end,
	},

	[R(WorldCityType.world_cup_training_field)] = {
        UnderNodeAddFiles = {"game.dragonWorldCup.S4.WorldCupS4AddUnders"},
        AddUnderNodeFunc = function(cityIndex) return addWorldCupS4Unders(cityIndex) end,
	},

	[R(WorldCityType.world_cup_supply_point)] = {
        UnderNodeAddFiles = {"game.dragonWorldCup.S4.WorldCupS4AddUnders"},
        AddUnderNodeFunc = function(cityIndex) return addWorldCupS4Unders(cityIndex) end,
	},

	[R(WorldCityType.world_cup_blessing_tower)] = {
        UnderNodeAddFiles = {"game.dragonWorldCup.S4.WorldCupS4AddUnders"},
        AddUnderNodeFunc = function(cityIndex) return addWorldCupS4Unders(cityIndex) end,
	},

	[R(WorldCityType.world_cup_medical_tower)] = {
        UnderNodeAddFiles = {"game.dragonWorldCup.S4.WorldCupS4AddUnders"},
        AddUnderNodeFunc = function(cityIndex) return addWorldCupS4Unders(cityIndex) end,
	},

	[R(WorldCityType.world_cup_dragon_tower)] = {
        UnderNodeAddFiles = {"game.dragonWorldCup.S4.WorldCupS4AddUnders"},
        AddUnderNodeFunc = function(cityIndex) return addWorldCupS4Unders(cityIndex) end,
	},

	[R(WorldCityType.world_cup_transferPoint)] = {
        UnderNodeAddFiles = {"game.dragonWorldCup.S4.WorldCupS4AddUnders"},
        AddUnderNodeFunc = function(cityIndex) return addWorldCupS4Unders(cityIndex) end,
	},

	[R(WorldCityType.HIT_DESINER_NPC)] = {
		TileCreateFiles = {"game.FestivalActivities.FiveAnniversary.FestivalActGiftWarBoxPopView"},
		TileCreateFunc = function (cityIndex) 
		local controller =  require("game.FestivalActivities.FestivalActHitDesignerCtr").getInstance()		     
		  controller:popMapHitDesignerPopView(cityIndex)		  
		  return nil
		end,
		UnderNodeAddFiles = {"game.FestivalActivities.FestivalActHitDesignerUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			CCLoadSprite:call("loadDynamicResourceByName", "HitDesigner_face")
			local controller =  require("game.FestivalActivities.FestivalActHitDesignerCtr").getInstance()		  
			return addFestivalActHitDesignerUnders(cityIndex, WorldCityType.HIT_DESINER_NPC,controller:getNPCUndersData())
		end
	},

	[R(WorldCityType.ANNUA_SEVEN_NPC)] = {	--永夜城市引导龙
		TileCreateFiles = {"game.guide.GuideEternalNightNpcTile"},
		TileCreateFunc = function (cityIndex) return GuideEternalNightNpcTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.guide.GuideEternalNightNpc"},
		AddUnderNodeFunc = function ( cityIndex )
			CCLoadSprite:call("loadDynamicResourceByName", "worldboss")
			return addGuideEternalNightNpc(cityIndex, WorldCityType.ANNUA_SEVEN_NPC)
		end
    },

    [R(WorldCityType.STALL)] = {
		-- 砍价王
		TileCreateFiles = {"game.FestivalActivities.BargainKing.BargainKingTile"},
		TileCreateFunc = function (cityIndex) return BargainKingTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.FestivalActivities.BargainKing.BargainKingAddUnders"},
		AddUnderNodeFunc = function(cityIndex) return addBargainKingAddUnders(cityIndex) end,
	},

	[R(WorldCityType.CrossThroneBuff)] = {
		TileCreateFiles = {"game.crossThrone.v2.CrossThroneBuffTowerTile"},
		TileCreateFunc = function (cityIndex) return CrossThroneBuffTowerTile.create(cityIndex) end,
		UnderNodeAddFiles = {"game.crossThrone.v2.CrossThroneBuffAddUnder"},
		AddUnderNodeFunc = function ( cityIndex )
			return addCrossThroneBuffUnders(cityIndex)
		end ,
	},

	[R(WorldCityType.HERO_CHALLENGE_BUILDING)] = {
        TileCreateFiles = {"game.hero.Awaken.Trial.HeroAwakenTrialPopView"},
        TileCreateFunc = function (cityIndex) return HeroAwakenTrialPopView.create(cityIndex) end,
        UnderNodeAddFiles = {"game.hero.Awaken.Trial.HeroAwakenTrialTile"},
        AddUnderNodeFunc = function ( cityIndex )
            return addHeroAwakenTrialTile(cityIndex)
        end ,
    },

	[R(WorldCityType.SA_KVK_BOSS)] = {
        UnderNodeAddFiles = {"game.seaWar.boss.SeaWarBossAddUnders"},
        AddUnderNodeFunc = function(cityIndex) return addSeaWarBossUnders(cityIndex) end,
	},

	[R(WorldCityType.SA_PVE_BOSS)] = {
        UnderNodeAddFiles = {"game.seaWar.boss.SeaWarBossAddUnders"},
        AddUnderNodeFunc = function(cityIndex) return addSeaWarBossUnders(cityIndex) end,
	},

	[R(WorldCityType.SA_THRONE)] = {
        TileCreateFiles = {"game.seaWar.throne.SeaWarThronePopView"},
        TileCreateFunc = function (cityIndex) return SeaWarThronePopView.create(cityIndex) end,
        UnderNodeAddFiles = {"game.seaWar.throne.SeaWarThroneTile"},
        AddUnderNodeFunc = function ( cityIndex )
            return addSeaWarThroneTile(cityIndex)
        end ,
    },

	[R(WorldCityType.SA_TREBUCHET)] = {
        TileCreateFiles = {"game.seaWar.throne.SeaWarTrebuchetPopView"},
        TileCreateFunc = function (cityIndex) return SeaWarTrebuchetPopView.create(cityIndex) end,
        UnderNodeAddFiles = {"game.seaWar.throne.SeaWarTrebuchetTile"},
        AddUnderNodeFunc = function ( cityIndex )
            return addSeaWarTrebuchetTile(cityIndex)
		end,
	},

	[R(WorldCityType.RAMADANLAMP)] = {
		--斋月灯
        -- TileCreateFiles = {"game.WelfareIntegrate.RamadanLamp.RamadanLampTile"},
		TileCreateFunc = function (cityIndex) 
			local controller =  require("game.WelfareIntegrate.RamadanLamp.RamadanLampController").getInstance()		     
			  controller:popMapRamadanLampPopView(cityIndex)		  
			  return nil
			end,
        UnderNodeAddFiles = {"game.WelfareIntegrate.RamadanLamp.RamadanLampBoxUnders"},
        AddUnderNodeFunc = function ( cityIndex )
            return addRamadanLampBoxUnders(cityIndex)
        end ,
    },
	[R(WorldCityType.BOSS_ATTACK)] = {
        TileCreateFunc = function (cityIndex) 
			require("game.activity.BossAttack.BossAttackCtl").getInstance():showPopview()
		end,
        UnderNodeAddFiles = {"game.activity.BossAttack.BossAttackBossUnders"},
        AddUnderNodeFunc = function ( cityIndex )
            return addBossAttackBossUnders(cityIndex)
		end,
	},

	[R(WorldCityType.SA_CHANCEL)] = {
		TileCreateFiles = {"game.seaWar.throne.SeaWarChancelPopView"},
		TileCreateFunc = function (cityIndex) return SeaWarChancelPopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.seaWar.throne.SeaWarChancelTile"},
		AddUnderNodeFunc = function(cityIndex) return createSeaWarChancelTile(cityIndex) end,
	},

	[R(WorldCityType.SA_TOWER_CURSE)] = {
		TileCreateFiles = {"game.seaWar.throne.SeaWarChancelPopView"},
		TileCreateFunc = function (cityIndex) return SeaWarChancelPopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.seaWar.throne.SeaWarChancelTile"},
		AddUnderNodeFunc = function(cityIndex) return createSeaWarChancelTile(cityIndex) end,
	},

	[R(WorldCityType.SA_SPRING)] = {
		TileCreateFiles = {"game.seaWar.throne.SeaWarSpringPopView"},
		TileCreateFunc = function (cityIndex) return SeaWarSpringPopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.seaWar.throne.SeaWarSpringTile"},
		AddUnderNodeFunc = function(cityIndex) return createSeaWarSpringTile(cityIndex) end,
	},

	[R(WorldCityType.SA_STATUE)] = {
		TileCreateFiles = {"game.seaWar.throne.SeaWarStatuePopView"},
		TileCreateFunc = function (cityIndex) return SeaWarStatuePopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.seaWar.throne.SeaWarStatueTile"},
		AddUnderNodeFunc = function(cityIndex) return createSeaWarStatueTile(cityIndex) end,
	},

	[R(WorldCityType.SA_KING_THRONE)] = {
        TileCreateFiles = {"game.seaWar.throne.SeaWarKingThronePopView"},
        TileCreateFunc = function (cityIndex) return SeaWarKingThronePopView:create(cityIndex) end,
        UnderNodeAddFiles = {"game.seaWar.throne.SeaWarKingThroneTile"},
        AddUnderNodeFunc = function ( cityIndex )
            return addSeaWarKingThroneTile(cityIndex)
        end ,
    },

	[R(WorldCityType.SA_KING_TREBUCHET)] = {
        TileCreateFiles = {"game.seaWar.throne.SeaWarKingTrebuchetPopView"},
        TileCreateFunc = function (cityIndex) return SeaWarKingTrebuchetPopView:create(cityIndex) end,
        UnderNodeAddFiles = {"game.seaWar.throne.SeaWarKingTrebuchetTile"},
        AddUnderNodeFunc = function ( cityIndex )
            return addSeaWarKingTrebuchetTile(cityIndex)
		end,
	},

	[R(WorldCityType.TERRITORIAL_WAR_CRYSTAL)] = { --198 领土战水晶矿
		TileCreateFiles = {"game.territorialWar.throne.TWCrystaTilePopView"},
		TileCreateFunc = function (cityIndex) return TWCrystaTilePopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.territorialWar.throne.TWCrystaTile"},
		AddUnderNodeFunc = function(cityIndex) return createTWCrystaTile(cityIndex) end,
	},

	[R(WorldCityType.TERRITORIAL_WAR_OLD_CASTLE)] = { --200 领土战古堡
		TileCreateFiles = {"game.territorialWar.throne.TWCastleTilePopView"},
		TileCreateFunc = function (cityIndex) return TWCastleTilePopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.territorialWar.throne.TWCastleTile"},
		AddUnderNodeFunc = function(cityIndex) return createTWCastleTile(cityIndex) end,
	},

	[R(WorldCityType.TERRITORIAL_WAR_WELL)] = { --202 领土战水井
		TileCreateFiles = {"game.territorialWar.throne.TWWellTilePopView"},
		TileCreateFunc = function (cityIndex) return TWWellTilePopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.territorialWar.throne.TWWellTile"},
		AddUnderNodeFunc = function(cityIndex) return createTWWellTile(cityIndex) end,
	},

	[R(WorldCityType.TERRITORIAL_WAR_DESERT_HAND)] = { --204 领土战沙漠之手
		TileCreateFiles = {"game.territorialWar.throne.TWDesertHandTilePopView"},
		TileCreateFunc = function (cityIndex) return TWDesertHandTilePopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.territorialWar.throne.TWDesertHandTile"},
		AddUnderNodeFunc = function(cityIndex) return createTWDesertHandTile(cityIndex) end,
	},

	[R(WorldCityType.TERRITORIAL_WAR_EYE_OF_TIME)] = { --206 领土战时光之眼
		TileCreateFiles = {"game.territorialWar.throne.TWEyeOfTimeTilePopView"},
		TileCreateFunc = function (cityIndex) return TWEyeOfTimeTilePopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.territorialWar.throne.TWEyeOfTimeTile"},
		AddUnderNodeFunc = function(cityIndex) return createTWEyeOfTimeTile(cityIndex) end,
	},

	[R(WorldCityType.TERRITORIAL_WAR_KNIGHT_STATUETTE)] = { --208 领土战骑士雕像
		TileCreateFiles = {"game.territorialWar.throne.TWKnightStatuetteTitlePopView"},
		TileCreateFunc = function (cityIndex) return TWKnightStatuetteTitlePopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.territorialWar.throne.TWKnightStatuetteTitle"},
		AddUnderNodeFunc = function(cityIndex) return createTWKnightStatuetteTitle(cityIndex) end,
	},

	[R(WorldCityType.TERRITORIAL_WAR_WARRIOR_STATUE)] = { --210 领土战勇士雕像
		TileCreateFiles = {"game.territorialWar.throne.TWWarriorStatueTilePopView"},
		TileCreateFunc = function (cityIndex) return TWWarriorStatueTilePopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.territorialWar.throne.TWWarriorStatueTile"},
		AddUnderNodeFunc = function(cityIndex) return createTWWarriorStatueTile(cityIndex) end,
	},

	[R(WorldCityType.WORLD_GIFT)] = {
		TileCreateFiles = {"game.activity.TutorialBoss.TutorialBossTreasure"},
		TileCreateFunc = function (cityIndex)
			return OpenWorldGiftTile(cityIndex)
		end,
		UnderNodeAddFiles = {"game.activity.TutorialBoss.TutorialBossTreasureUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			return AddWorldGiftUnders(cityIndex)
		end
	},
	[R(WorldCityType.WORLD_RESOURCE_ITEM)] = {
		TileCreateFiles = {"game.activity.TutorialBoss.ResourceItemPopView"},
		TileCreateFunc = function (cityIndex)
			return OpenResourceItemTile(cityIndex)
		end,
		UnderNodeAddFiles = {"game.activity.TutorialBoss.ResourceItemUnders"},
		AddUnderNodeFunc = function(cityIndex)
			return AddResourceItemUnders(cityIndex)
		end
	},

	[R(WorldCityType.TERRITORY_WORLD_RESOURCE)] = { --218 联盟玩法资源点
		TileCreateFiles = {"game.AlliancePlayMethod.territoryWorldResBtn"}, --联盟资源点弹出框
		TileCreateFunc = function (cityIndex) return territoryWorldResBtn:create(cityIndex) end,
		UnderNodeAddFiles = {"game.AlliancePlayMethod.allianceBuildingTile"},
		AddUnderNodeFunc = function(cityIndex) return createAllianceResBuildingTile(cityIndex) end,
	},
   
	
	[R(WorldCityType.TERRITORY_RESOURECE_BUILD)] = { --联盟资源建筑点 - 村庄 1格
		TileCreateFiles = {"game.AlliancePlayMethod.allianceVillagePopViewBtns"},
		TileCreateFunc = function (cityIndex) return allianceVillagePopViewBtns:create(cityIndex) end,
		UnderNodeAddFiles = {"game.AlliancePlayMethod.allianceBuildingTile"},
		AddUnderNodeFunc = function(cityIndex) return createAllianceVillageTile(cityIndex) end,
	},

	[R(WorldCityType.TERRITORY_RESOURECE_STONE)] = { --224 石料场
		TileCreateFiles = {"game.AlliancePlayMethod.allianceStonePopViewBtns"},
		TileCreateFunc = function (cityIndex) return allianceStonePopViewBtns:create(cityIndex) end,
		UnderNodeAddFiles = {"game.AlliancePlayMethod.allianceBuildingTile"},
		AddUnderNodeFunc = function(cityIndex) return createAllianceStoneTile(cityIndex) end,
	},



	[R(WorldCityType.TERRITORY_NEVERLAND_RANCH)] = { --梦幻庄园
		TileCreateFiles = {"game.AlliancePlayMethod.allianceNeverlaRanchPopViewBtns"},
		TileCreateFunc = function (cityIndex) return allianceNeverlaRanchPopViewBtns:create(cityIndex) end,
		UnderNodeAddFiles = {"game.AlliancePlayMethod.allianceBuildingTile"},
		AddUnderNodeFunc = function(cityIndex) return createNeverlaRanchTile(cityIndex) end,
	},
	
	[R(WorldCityType.TERRITORY_TREE_V2)] = { --联盟树
		TileCreateFiles = {"game.TerritoryTtreeV2.TerritoryTreeV2Btns"},
		TileCreateFunc = function (cityIndex) return TerritoryTreeV2Btns:create(cityIndex) end,
		UnderNodeAddFiles = {"game.TerritoryTtreeV2.TerritoryTreeV2Tile"},
		AddUnderNodeFunc = function(cityIndex) return createTreeTile(cityIndex) end,
	},

	[R(WorldCityType.HEIQISHI_BUILD)] = {
		UnderNodeAddFiles = {"game.activity.Heiqishi.HeiqishiUnders"},
		AddUnderNodeFunc = function ( cityIndex )
		return addHeiqishiUnders(cityIndex)
		end
	},

	[R(WorldCityType.DB_TERRITORIAL_WAR_CRYSTAL)] = { --264 巨龙领土战水晶矿
		TileCreateFiles = {"game.dragonBattle.S11DBTerritorialWar.throne.DBTWCrystaTilePopView"},
		TileCreateFunc = function (cityIndex) return DBTWCrystaTilePopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.dragonBattle.S11DBTerritorialWar.throne.DBTWCrystaTile"},
		AddUnderNodeFunc = function(cityIndex) return createDBTWCrystaTile(cityIndex) end,
	},

	[R(WorldCityType.DB_TERRITORIAL_WAR_OLD_CASTLE)] = { --252 巨龙领土战古堡 
		TileCreateFiles = {"game.dragonBattle.S11DBTerritorialWar.throne.DBTWCastleTilePopView"},
		TileCreateFunc = function (cityIndex) return DBTWCastleTilePopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.dragonBattle.S11DBTerritorialWar.throne.DBTWCastleTile"},
		AddUnderNodeFunc = function(cityIndex) return createDBTWCastleTile(cityIndex) end,
	},

	[R(WorldCityType.DB_TERRITORIAL_WAR_WELL)] = { --254 巨龙领土战水井
		TileCreateFiles = {"game.dragonBattle.S11DBTerritorialWar.throne.DBTWWellTilePopView"},
		TileCreateFunc = function (cityIndex) return DBTWWellTilePopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.dragonBattle.S11DBTerritorialWar.throne.DBTWWellTile"},
		AddUnderNodeFunc = function(cityIndex) return createDBTWWellTile(cityIndex) end,
	},

	[R(WorldCityType.DB_TERRITORIAL_WAR_DESERT_HAND)] = { --256 巨龙领土战沙漠之手
		TileCreateFiles = {"game.dragonBattle.S11DBTerritorialWar.throne.DBTWDesertHandTilePopView"},
		TileCreateFunc = function (cityIndex) return DBTWDesertHandTilePopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.dragonBattle.S11DBTerritorialWar.throne.DBTWDesertHandTile"},
		AddUnderNodeFunc = function(cityIndex) return createDBTWDesertHandTile(cityIndex) end,
	},

	[R(WorldCityType.DB_TERRITORIAL_WAR_EYE_OF_TIME)] = { --258 巨龙领土战时光之眼
		TileCreateFiles = {"game.dragonBattle.S11DBTerritorialWar.throne.DBTWEyeOfTimeTilePopView"},
		TileCreateFunc = function (cityIndex) return DBTWEyeOfTimeTilePopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.dragonBattle.S11DBTerritorialWar.throne.DBTWEyeOfTimeTile"},
		AddUnderNodeFunc = function(cityIndex) return createDBTWEyeOfTimeTile(cityIndex) end,
	},

	[R(WorldCityType.DB_TERRITORIAL_WAR_KNIGHT_STATUETTE)] = { --260 巨龙领土战骑士雕像
		TileCreateFiles = {"game.dragonBattle.S11DBTerritorialWar.throne.DBTWKnightStatuetteTitlePopView"},
		TileCreateFunc = function (cityIndex) return DBTWKnightStatuetteTitlePopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.dragonBattle.S11DBTerritorialWar.throne.DBTWKnightStatuetteTitle"},
		AddUnderNodeFunc = function(cityIndex) return createDBTWKnightStatuetteTitle(cityIndex) end,
	},

	[R(WorldCityType.DB_TERRITORIAL_WAR_WARRIOR_STATUE)] = { --262 巨龙领土战勇士雕像
		TileCreateFiles = {"game.dragonBattle.S11DBTerritorialWar.throne.DBTWWarriorStatueTilePopView"},
		TileCreateFunc = function (cityIndex) return DBTWWarriorStatueTilePopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.dragonBattle.S11DBTerritorialWar.throne.DBTWWarriorStatueTile"},
		AddUnderNodeFunc = function(cityIndex) return createDBTWWarriorStatueTile(cityIndex) end,
	},

	---------------------天空战场建筑-------------------------
	[R(WorldCityType.SKYBATTLEFIELD_TAX_STATION)] = {
		TileCreateFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFEStationTile"},
		TileCreateFunc = function (cityIndex) return SBFEStationTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFEStationAddUnders"},
		AddUnderNodeFunc = function(cityIndex) return addSBFEStationAddUnders(cityIndex) end,
	},

	[R(WorldCityType.SKYBATTLEFIELD_ROBBING_DARTS)] = {
		TileCreateFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFECamelTile"},
		TileCreateFunc = function (cityIndex) return SBFECamelTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFECamelAddUnders"},
		AddUnderNodeFunc = function(cityIndex) return addSBFECamelAddUnders(cityIndex) end,
	},

	[R(WorldCityType.SKYBATTLEFIELD_WALL)] = {
		TileCreateFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFWallTile"},
		TileCreateFunc = function (cityIndex) return SBFWallTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFWallAddUnders"},
		AddUnderNodeFunc = function(cityIndex) return addSBFWallAddUnders(cityIndex) end,
	},

	[R(WorldCityType.SKYBATTLEFIELD_OUTER_GATE)] = {
		TileCreateFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFOuterGateTile"},
		TileCreateFunc = function (cityIndex) return SBFOuterGateTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFOuterGateAddUnders"},
		AddUnderNodeFunc = function(cityIndex) return addSBFOuterGateAddUnders(cityIndex) end,
	},

	[R(WorldCityType.SKYBATTLEFIELD_INNER_GATE)] = {
		TileCreateFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFInnerGateTile"},
		TileCreateFunc = function (cityIndex) return SBFInnerGateTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFInnerGateAddUnders"},
		AddUnderNodeFunc = function(cityIndex) return addSBFInnerGateAddUnders(cityIndex) end,
	},

	[R(WorldCityType.SKYBATTLEFIELD_GODDESS)] = {
		TileCreateFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFGoddessTile"},
		TileCreateFunc = function (cityIndex) return SBFGoddessTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFGoddessAddUnders"},
		AddUnderNodeFunc = function(cityIndex) return addSBFGoddessAddUnders(cityIndex) end,
	},
    
	[R(WorldCityType.SKY_GODDESS_OCCUPT)] = {
		TileCreateFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFGoddessOccuptTile"},
		TileCreateFunc = function (cityIndex) return SBFGoddessOccuptTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFGoddessOccuptAddUnders"},
		AddUnderNodeFunc = function(cityIndex) return addSBFGoddessOccuptAddUnders(cityIndex) end,
	},

	[R(WorldCityType.SKYBATTLEFIELD_GATE_WAY)] = {
		TileCreateFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFGateWayTile"},
		TileCreateFunc = function (cityIndex) return SBFGateWayTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFGateWayAddUnders"},
		AddUnderNodeFunc = function(cityIndex) return addSBFGateWayAddUnders(cityIndex) end,
	},

	
	[R(WorldCityType.SKYBATTLEFIELD_STRONGPOINT)] = {
		TileCreateFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFStrongPointTile"},
		TileCreateFunc = function (cityIndex) return SBFStrongPointTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFStrongPointAddUnders"},
		AddUnderNodeFunc = function(cityIndex) return addSBFStrongPointAddUnders(cityIndex) end,
	},
     
	[R(WorldCityType.SKY_STRONGPOINT2)] = {
		TileCreateFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFStrongPoint2Tile"},
		TileCreateFunc = function (cityIndex) return SBFStrongPoint2Tile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFStrongPoint2AddUnders"},
		AddUnderNodeFunc = function(cityIndex) return addSBFStrongPoint2AddUnders(cityIndex) end,
	},

	[R(WorldCityType.SKYBATTLEFIELD_BIG_RESOURCE)] = {
		TileCreateFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFBigResourceTile"},
		TileCreateFunc = function (cityIndex) return SBFBigResourceTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFBigResourceAddUnders"},
		AddUnderNodeFunc = function(cityIndex) return addSBFBigResourceAddUnders(cityIndex) end,
	},
     
	
	[R(WorldCityType.SKY_NPC)] = {
		TileCreateFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFNpcTile"},
		TileCreateFunc = function (cityIndex) return SBFNpcTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFNpcAddUnders"},
		AddUnderNodeFunc = function(cityIndex) return addSBFNpcAddUnders(cityIndex) end,
	},

	[R(WorldCityType.SKY_RESOURCE)] = {
		TileCreateFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFSmallResourceTile"},
		TileCreateFunc = function (cityIndex) return SBFSmallResourceTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFSmallResourceAddUnders"},
		AddUnderNodeFunc = function(cityIndex) return addSBFSmallResourceAddUnders(cityIndex) end,
	}, 

	[R(WorldCityType.SKY_MECHANICAL_CAMP)] = {
		TileCreateFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFMechanicalCampTile"},
		TileCreateFunc = function (cityIndex) return SBFMechanicalCampTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFMechanicalCampUnders"},
		AddUnderNodeFunc = function(cityIndex) return addSBFMechanicalCampUnders(cityIndex) end,
	},


	[R(WorldCityType.SKY_ASSEMBLY_HALL)] = {
		TileCreateFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFAssemblyHallTile"},
		TileCreateFunc = function (cityIndex) return SBFAssemblyHallTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFAssemblyHallUnders"},
		AddUnderNodeFunc = function(cityIndex) return addSBFAssemblyHallUnders(cityIndex) end,
	},

	[R(WorldCityType.SKY_BUILDING_LOCATION)] = {
		TileCreateFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFBuildingLocationTile"},
		TileCreateFunc = function (cityIndex) return SBFBuildingLocationTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.SkyBattlefield.SBFBuild.ui.SBFBuildingLocationUnders"},
		AddUnderNodeFunc = function(cityIndex) return addSBFBuildingLocationUnders(cityIndex) end,
	},
    
	-- [R(WorldCityType.SKY_SUPER_MONSTER)] = {
	-- 	TileCreateFiles = {"game.Battlefield.SuperCampsiteRallyTilePanel"},
	-- 	TileCreateFunc = function (cityIndex) return SuperCampsiteRallyTilePanel:create(cityIndex) end,
	-- 	UnderNodeAddFiles = {"game.Battlefield.SuperCampsiteRallyUnderNode"},
	-- 	AddUnderNodeFunc = function ( cityIndex )
	-- 		return AddSuperCampsiteRallyUnderNode(cityIndex)
	-- 	end ,
	-- },
	[R(WorldCityType.CLASH_CIVILIZATION_FALL_MATERIAL)] = { -- 纷争古迹破碎掉落材料
		TileCreateFiles = {"game.NewWorld.fallMaterial.FactionFallMaterialBoxPopView"},
		TileCreateFunc = function (cityIndex)
		  	local controller =  require("game.NewWorld.fallMaterial.FactionFallMaterialBoxCtr").getInstance()		     
		  	controller:popMapFallMaterialBoxUnderPopView(cityIndex)		  
		  	return nil
		end,
		UnderNodeAddFiles = {"game.NewWorld.fallMaterial.FactionFallMaterialBoxUnders"},
		AddUnderNodeFunc = function ( cityIndex )
			CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")
			CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face2")
			return addFactionFallMaterialBoxUnders(cityIndex, WorldCityType.CLASH_CIVILIZATION_FALL_MATERIAL)
		end
	},
	[R(WorldCityType.TRADE_CARAVAN)] = {
		-- TileCreateFiles = {"game.commercialDarts.StationTile"},
		-- TileCreateFunc = function (cityIndex) return StationTile:create(cityIndex) end,
		UnderNodeAddFiles = {"game.TradeCaravan.TradeCaravanStationAddUnders"},
		AddUnderNodeFunc = function(cityIndex) return addTradeCaravanStationAddUnders(cityIndex) end,
	},
	[R(WorldCityType.DRAGON_BATTLE_CRYSTAL_RESOURCE)] = { -- 巨龙晶矿
		TileCreateFiles = {"game.dragonBattle.S13.DragonBattleCrystalResourceTitlePopView"},
		TileCreateFunc = function (cityIndex) return DragonBattleCrystalResourceTitlePopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.dragonBattle.S13.DragonBattleCrystalResourceTitle"},
		AddUnderNodeFunc = function(cityIndex) return createDBCrystalResourceTitle(cityIndex, WorldCityType.DRAGON_BATTLE_CRYSTAL_RESOURCE) end,
	},
	[R(WorldCityType.Crystal)] = {--24水晶
        TileCreateFiles = {"game.dragonBattle.S13.throne.DBCrystalPopView"},
		TileCreateFunc = function (cityIndex) return DBCrystalPopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.dragonBattle.S13.throne.DBCrystalTile"},
		AddUnderNodeFunc = function(cityIndex) return createCrystalTile(cityIndex, WorldCityType.Crystal) end,
	},
	[R(WorldCityType.Armory)] = { --26军械库
        TileCreateFiles = {"game.dragonBattle.S13.throne.DBArmoryPopView"},
		TileCreateFunc = function (cityIndex) return DBArmoryPopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.dragonBattle.S13.throne.DBArmoryTile"},
		AddUnderNodeFunc = function(cityIndex) return createArmoryTile(cityIndex, WorldCityType.Armory) end,
	},
	[R(WorldCityType.TrainingField)] = { --28训练场
        TileCreateFiles = {"game.dragonBattle.S13.throne.DBTrainingFieldPopView"},
		TileCreateFunc = function (cityIndex) return DBTrainingFieldPopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.dragonBattle.S13.throne.DBTrainingFieldTile"},
		AddUnderNodeFunc = function(cityIndex) return createTrainingFieldTile(cityIndex, WorldCityType.TrainingField) end,
	},
	[R(WorldCityType.SupplyPoint)] = { --30供给点
        TileCreateFiles = {"game.dragonBattle.S13.throne.DBSupplyPointPopView"},
		TileCreateFunc = function (cityIndex) return DBSupplyPointPopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.dragonBattle.S13.throne.DBSupplyPointTile"},
		AddUnderNodeFunc = function(cityIndex) return createSupplyPointTile(cityIndex, WorldCityType.SupplyPoint) end,
	},
	[R(WorldCityType.BessingTower)] = { --31祝福塔
        TileCreateFiles = {"game.dragonBattle.S13.throne.DBBessingTowerPopView"},
		TileCreateFunc = function (cityIndex) return DBBessingTowerPopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.dragonBattle.S13.throne.DBBessingTowerTile"},
		AddUnderNodeFunc = function(cityIndex) return createBessingTowerTile(cityIndex, WorldCityType.BessingTower) end,
	},
	[R(WorldCityType.MedicalTower)] = { --32医疗塔
        TileCreateFiles = {"game.dragonBattle.S13.throne.DBMedicalTowerPopView"},
		TileCreateFunc = function (cityIndex) return DBMedicalTowerPopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.dragonBattle.S13.throne.DBMedicalTowerTile"},
		AddUnderNodeFunc = function(cityIndex) return createMedicalTowerTile(cityIndex, WorldCityType.MedicalTower) end,
	},
	[R(WorldCityType.DragonTower)] = { --33龙塔
        TileCreateFiles = {"game.dragonBattle.S13.throne.DBDragonTowerPopView"},
		TileCreateFunc = function (cityIndex) return DBDragonTowerPopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.dragonBattle.S13.throne.DBDragonTowerTile"},
		AddUnderNodeFunc = function(cityIndex) return createDragonTowerTile(cityIndex, WorldCityType.DragonTower) end,
	},
	[R(WorldCityType.Barracks)] = { --34兵营 骑士大厅
        TileCreateFiles = {"game.dragonBattle.S13.throne.DBBarracksPopView"},
		TileCreateFunc = function (cityIndex) return DBBarracksPopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.dragonBattle.S13.throne.DBBarracksTile"},
		AddUnderNodeFunc = function(cityIndex) return createBarracksTile(cityIndex, WorldCityType.Barracks) end,
	},
	[R(WorldCityType.TransferPoint)] = { --36传送点
        TileCreateFiles = {"game.dragonBattle.S13.throne.DBTransferPointPopView"},
		TileCreateFunc = function (cityIndex) return DBTransferPointPopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.dragonBattle.S13.throne.DBTransferPointTile"},
		AddUnderNodeFunc = function(cityIndex) return createTransferPointTile(cityIndex, WorldCityType.TransferPoint) end,
	},
	[R(WorldCityType.DRAGON_BATTLE_ABANDON_SUPPLY)] = {
        TileCreateFiles = {"game.dragonBattle.S13.throne.DBAbandonSupplyPopView"},
		TileCreateFunc = function (cityIndex) return DBAbandonSupplyPopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.dragonBattle.S13.throne.DBAbandonSupplyTile"},
		AddUnderNodeFunc = function(cityIndex) return createAbandonSupplyTile(cityIndex, WorldCityType.DRAGON_BATTLE_ABANDON_SUPPLY) end,
	},
	[R(WorldCityType.DRAGON_BATTLE_ABANDON_BLESSING_TOWER)] = {
        TileCreateFiles = {"game.dragonBattle.S13.throne.DBAbandonSupplyPopView"},
		TileCreateFunc = function (cityIndex) return DBAbandonSupplyPopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.dragonBattle.S13.throne.DBAbandonSupplyTile"},
		AddUnderNodeFunc = function(cityIndex) return createAbandonSupplyTile(cityIndex, WorldCityType.DRAGON_BATTLE_ABANDON_BLESSING_TOWER) end,
	},
	[R(WorldCityType.DRAGON_BATTLE_ABANDON_RELAY_STATION)] = {
        TileCreateFiles = {"game.dragonBattle.S13.throne.DBAbandonSupplyPopView"},
		TileCreateFunc = function (cityIndex) return DBAbandonSupplyPopView:create(cityIndex) end,
		UnderNodeAddFiles = {"game.dragonBattle.S13.throne.DBAbandonSupplyTile"},
		AddUnderNodeFunc = function(cityIndex) return createAbandonSupplyTile(cityIndex, WorldCityType.DRAGON_BATTLE_ABANDON_RELAY_STATION) end,
	},
	[R(WorldCityType.NEW_ALLIANCE_BOSS)] = { --新联盟boss
		TileCreateFiles = {"game.allianceBossNew.NewAllianceBossPopViewBtns"},
		TileCreateFunc = function (cityIndex) return NewAllianceBossPopViewBtns:create(cityIndex) end,
		UnderNodeAddFiles = {"game.AlliancePlayMethod.allianceBuildingTile"},
		AddUnderNodeFunc = function(cityIndex) return createNewAllianceBossTile(cityIndex) end,
	},
	[R(WorldCityType.NEUTRAL_OP)] = { --新联盟boss
		TileCreateFiles = {"game.NewWorldNeural.newWorldNeuralBtn"},
		TileCreateFunc = function (cityIndex) return newWorldNeuralBtn:create(cityIndex) end,
		UnderNodeAddFiles = {"game.NewWorldNeural.newWorldNeuralTile"},
		AddUnderNodeFunc = function(cityIndex) return addnewWorldNeuralTile(cityIndex) end,
	},
}

local WorldBossTileTable =
{
	--暗影之龙
	[R(WorldBossType.WorldBossType_ShadowDragon)] = {
		TileCreateFiles = {"game.WelfareIntegrate.shadowDragon.integrateShadowTile"},
		TileCreateFunc = function (cityIndex) return integrateShadowTile:create(cityIndex) end,
	},

	--孤独的旅行者·莫奈特
	[R(WorldBossType.WorldBossType_Monet)] = {
		TileCreateFiles = {"game.WelfareIntegrate.monet.integrateMonetTile"},
		TileCreateFunc = function (cityIndex) return integrateMonetTile:create(cityIndex) end,
	},
 


	--烈阳龙
	[R(WorldBossType.WorldBossType_NEWELITE2)] = {
		TileCreateFiles = {"game.WelfareIntegrate.shadowDragon.integrateShadowTile"},
		TileCreateFunc = function (cityIndex) return integrateShadowTile:create(cityIndex) end,
	},

	--暗影之主
	[R(WorldBossType.WorldBossType_Vampire)] = {
		TileCreateFiles = {"game.Vampire.VampireMainView"},
		TileCreateFunc = function (cityIndex) 
			if CCCommonUtilsForLua:isFunOpenByKey("vampire_coming") == false or isCrossServerNow() then
				LuaController:flyHint("", "", getLang("610002"))   --610002=跨服时，不可使用本功能
				return false
			else
				return Drequire("game.Vampire.VampireMainView"):create()
			end
		end,
	},
	--世界杯-冰龙
	[R(WorldBossType.WorldBossType_World_Cup_Ice_Dragon)] = {
		TileCreateFiles = {"game.dragonWorldCup.S5.WorldCupDragonTile"},
		TileCreateFunc = function (cityIndex) return WorldCupDragonTile:create(cityIndex) end,
	},

	--世界杯-火龙
	[R(WorldBossType.WorldBossType_World_Cup_Fire_Dragon)] = {
		TileCreateFiles = {"game.dragonWorldCup.S5.WorldCupDragonTile"},
		TileCreateFunc = function (cityIndex) return WorldCupDragonTile:create(cityIndex) end,
	},

	--世界杯-风龙
	[R(WorldBossType.WorldBossType_World_Cup_Wind_Dragon)] = {
		TileCreateFiles = {"game.dragonWorldCup.S5.WorldCupDragonTile"},
		TileCreateFunc = function (cityIndex) return WorldCupDragonTile:create(cityIndex) end,
	},

	--世界杯-雷龙
	[R(WorldBossType.WorldBossType_World_Cup_Thunder_Dragon)] = {
		TileCreateFiles = {"game.dragonWorldCup.S5.WorldCupDragonTile"},
		TileCreateFunc = function (cityIndex) return WorldCupDragonTile:create(cityIndex) end,
	},
	--新手boss
	[R(WorldBossType.WorldBossType_Tutorial)] = {
		TileCreateFiles = {"game.activity.TutorialBoss.TutorialBossView"},
		TileCreateFunc = function (cityIndex) 
			if not TutorialBossController:getInstance():isOpen() then
				LuaController:flyHint("", "", getLang("610002"))   --610002=跨服时，不可使用本功能
				return false
			else
				return Drequire('game.activity.TutorialBoss.TutorialBossView'):create(true)
			end
		end,
	},
	--火鹰boss
	[R(WorldBossType.WorldBossType_FireEagle)] = {
		TileCreateFiles = {"game.activity.TutorialBoss.TutorialBossView"},
		TileCreateFunc = function (cityIndex) 
			if not FireEagleBossController:getInstance():isOpen() then
				LuaController:flyHint("", "", getLang("610002"))   --610002=跨服时，不可使用本功能
				return false
			else
				local control = FireEagleBossController:getInstance()
				return Drequire('game.activity.TutorialBoss.TutorialBossView'):create(true, control)
			end
		end,
	},
	
	[R(WorldBossType.WorldBossType_DHBoss_Camp1)] = {

		TileCreateFunc = function (cityIndex)  
			 local controller = require("game.activity.DunHuangBoss.DHBossController").getInstance()
			 return controller:viewLayerForCamp(1) 
		end,
	},

	[R(WorldBossType.WorldBossType_DHBoss_Camp2)] = {
		TileCreateFunc = function (cityIndex)  
			local controller = require("game.activity.DunHuangBoss.DHBossController").getInstance()
			return controller:viewLayerForCamp(2) 
		 end,
	},
	-- 敦煌龙
	[R(WorldBossType.WorldBossType_DunhuangDragon)] = {
		TileCreateFiles = {"game.activity.DunhuangDragon.DHDragonView"},
		TileCreateFunc = function (cityIndex) 
			return Drequire('game.activity.DunhuangDragon.DHDragonView'):create(true)
		end,
	},


	

}

function createLuaTile(cityIndex)
	local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	if cityInfo == nil then
    	MyPrint("worldMapViewForLua:createLuaTile fail for cityInfo is nil")
		return nil
	end

	local luaType = cityInfo:getProperty("luaType")

	if cityInfo:getProperty("cityType") ~= WorldCityType.LuaNewTile then
		luaType = cityInfo:getProperty("cityType")
	end
	MyPrint("worldMapViewForLua:createLuaTile ", cityIndex, luaType)
	if nil == luaType then return nil end
	if luaType == WorldCityType.SKYBATTLEFIELD_WALL then return nil end --城墙不响应事件
	local tf = LuaTileTable[R(luaType)]
	if tf then
		if nil ~= tf.TileCreateFiles then
			for kk, vv in pairs(tf.TileCreateFiles) do
				myRequire(vv)
			end
		end
		if nil ~= tf.TileCreateFunc then
			return tf.TileCreateFunc(cityIndex)
		end
	end

	--世界Boss暂时只需要只需要处理tile
	if luaType == WorldCityType.tile_HpWorldBoss then
		local bossType = cityInfo:getProperty("hpWorldBossInfo"):getProperty("type")
		local bf = WorldBossTileTable[R(bossType)]
		if bf and nil ~= bf.TileCreateFiles then
			for kk, vv in pairs(bf.TileCreateFiles) do
				myRequire(vv)
			end
		end
		
		if bf and nil ~= bf.TileCreateFunc then
			return bf.TileCreateFunc(cityIndex)
		end
	end
end

function addLuaWorldUnderNode(cityIndex)
	MyPrint("addLuaWorldUnderNode cityIndex is "..tostring(cityIndex))
	local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	if cityInfo == nil then
    	MyPrint("worldMapViewForLua:addLuaWorldUnderNode fail for cityInfo is nil")
		return nil
	end

	local worldmap = WorldMapView:call("instance")
	if worldmap == nil then
		return nil
	end

	local luaType = cityInfo:getProperty("luaType")
	
	if cityInfo:getProperty("cityType") ~= WorldCityType.LuaNewTile then
		luaType = cityInfo:getProperty("cityType")
	end
	MyPrint("addLuaWorldUnderNode luaType is .. ", luaType)
    
	local tf = LuaTileTable[R(luaType)]
	if tf then
		if nil ~= tf.UnderNodeAddFiles then
			for kk, vv in pairs(tf.UnderNodeAddFiles) do
				myRequire(vv)
			end
		end
		if nil ~= tf.AddUnderNodeFunc then
			return tf.AddUnderNodeFunc(cityIndex)
		end
	end
end

function getFavoriteTileName(param)
	MyPrint("getFavoriteTileName")
	local cityInfo = WorldController:call("getCityInfoByIndex", param.cityIndex)
	if cityInfo == nil then
		MyPrint("worldMapViewForLua:getFavoriteTileName fail for cityInfo is nil")
		return
	end

	local luaType = cityInfo:getProperty("luaType")
	if WorldCityType.LuaNewTile ~= cityInfo:getProperty("cityType") then
		luaType = cityInfo:getProperty("cityType")
	end

	MyPrint("luaType ", luaType)

	if luaType == WorldCityType.KingdomMiracle then
		return getLang("165009")
	elseif luaType == WorldCityType.NeutralLand_Resource then
		local dataMap = cityInfo:call("getLuaMap")
	    if dataMap == nil then
	    	return nil
	    end

	    if dataMap.id == nil then
	    	return nil
	    end

	    local resId = tostring(dataMap.id)
	    local level = tonumber(CCCommonUtilsForLua:call("getPropById", resId, "level"))
	    local name = CCCommonUtilsForLua:call("getPropById", resId, "name")

	    return "Lv."..tostring(level).." "..getLang(name)
	elseif luaType == WorldCityType.NeutralLand_Tower then
		local dataMap = cityInfo:call("getLuaMap")
	    if dataMap == nil then
	    	return nil
	    end

		if dataMap.itemid == nil then
			return
		end

		local itemId = dataMap.itemid
		return CCCommonUtilsForLua:call("getNameById", itemId)
	elseif luaType == WorldCityType.nationalwar_mine then
		local dataMap = cityInfo:call("getLuaMap")
	    if dataMap == nil then
	    	return nil
	    end

	    if dataMap.id == nil then
	    	return nil
	    end

	    local resId = tostring(dataMap.id)
	    local level = tonumber(CCCommonUtilsForLua:call("getPropById", resId, "level"))
	    local name = CCCommonUtilsForLua:call("getPropById", resId, "name")

	    return "Lv."..tostring(level).." "..getLang(name)
	elseif luaType == WorldCityType.nationalwar_buff_building then
		local dataMap = cityInfo:call("getLuaMap")
	    if dataMap == nil then
	    	return nil
	    end

		if dataMap.itemid == nil then
			return
		end

		local itemId = dataMap.itemid
		return CCCommonUtilsForLua:call("getNameById", itemId)
	elseif luaType == WorldCityType.DEFENSOR then
		local luaData = cityInfo:call("getLuaData")
		if nil == luaData then
			return nil
		end
		local defensorId = luaData:valueForKey("di"):getCString()
		require("game.protector.ProtectorController")
		local defensorInfo = ProtectorController.getInstance():getProtectorInfoById(defensorId)
		if nil == defensorInfo then
			return nil
		end

		return defensorInfo:getName()
	elseif luaType == WorldCityType.NewResourceBattleTile then

		local luaData = cityInfo:call("getLuaData")
		if nil == luaData then
			return nil 
		end
		local resId = luaData:valueForKey("t1"):getCString()
		local name = CCCommonUtilsForLua:call("getPropById", resId, "name")
		name = getLang(name)
		return name
	elseif luaType == WorldCityType.Civilization_castle then
		return getLang("310000")
	elseif luaType == WorldCityType.dark_civilization then
		local DarkCivilizationCtr = require('game.darkCivilization.DarkCivilizationCtr')
		local name = getLang(DarkCivilizationCtr.getInstance():getCityProByIndex('k4', param.cityIndex))
		return name
	elseif luaType == WorldCityType.HERO_CHALLENGE_BUILDING then
		local hatCtrl = require("game.hero.Awaken.Trial.HeroAwakenTrialController").getInstance()
		local point = WorldController:call("getPointByIndex", tonumber(param.cityIndex))
		local name = hatCtrl:getBuildingNameByPoint(point)
		return name
	elseif luaType == WorldCityType.TERRITORY_TREE_V2 then
		local name = getLang("52660658")
		return name
	elseif luaType == WorldCityType.SuperCampsiteRally then
		local dataMap = cityInfo:call("getLuaMap")
	    if dataMap then
			local name = getLang(dataMap.name)
	    	return "Lv."..dataMap.level.." "..name
	    end
	elseif luaType == WorldCityType.TERRITORY_WORLD_RESOURCE then
		local buildCtr = require("game.AlliancePlayMethod.allianceBuildingCtl").getInstance()
		local name = buildCtr:getResNameByType(nil, cityInfo)
		return name
	elseif luaType == WorldCityType.NEUTRAL_OP then
		local dataMap = cityInfo:call("getLuaMap")
		if dataMap == nil then
			return nil
		end
		local opConfigId = dataMap.opConfigId or dataMap["opConfigId"]
		local nwc = require("game.NewWorldNeural.NewWorldNeuralController").getInstance()
		return nwc:mailTargetDisplayNameFromData({ opConfigId = opConfigId })
	else
		return nil
	end
end
