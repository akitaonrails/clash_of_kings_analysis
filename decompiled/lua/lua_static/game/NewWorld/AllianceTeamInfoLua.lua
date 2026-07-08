local AllianceTeamInfoLua = class("AllianceTeamInfoLua")
local YuanJunInfoLua = Drequire("game.NewWorld.YuanJunInfoLua")

function AllianceTeamInfoLua:ctor(data)
    self:parseInfo(data)
    return self
end

function AllianceTeamInfoLua:parseInfo(data)
	self.m_targetCityLevel = 1;
    self.m_monsterCount = 0;
    self.m_attackUid = data.attackUid or ""
    self.m_attackName = data.attackName or ""
    self.m_targetPic = data.targetPic or ""
    self.m_targetPicVer = tonumber(data.targetPicVer or "0")
    self.m_targetAIcon = data.targetAIcon or ""
    self.m_faction = data.faction or ""
    self.m_waitTime = 0
    if data.waitTime then
        self.m_waitTime = GlobalDataCtr.changeTime(tonumber(data.waitTime) / 1000 or 0)
    end
    self.m_currSoldiers = tonumber(data.currSoldiers or "0")
    self.m_maxSoldiers = tonumber(data.maxSoldiers or "0")
    self.m_targetUid = data.targetUid or ""

    self.m_targetId = tonumber(data.targetId or "0") -- 是否有targetId，来判断是攻城车/集结矿车

    self.m_targetType = tonumber(data.targetType or "0")
    self.option_build_id = tonumber(data.option_build_id or "0")

    self.m_attackId = tonumber(data.attackId or "0")
    self.m_type = tonumber(data.type or "0")
    self.m_targetName = data.targetName or ""
    self.m_targetAName = data.targetAName or ""
    self.m_targetRace = tonumber(data.targetRace or "-1")
    self.m_attackAName = data.attackAName or ""
    self.m_teamId = data.teamId or ""
    self.m_attackAIcon = data.attackAIcon or ""
    self.m_mySide = tonumber(data.mySide or "0")
    self.m_attackAAbb = data.attackAAbbr or ""
    self.m_attackPic = data.attackPic or ""
    self.m_attackPicVer = tonumber(data.attackPicVer or "0")
    self.m_targetAAbbr = data.targetAAbbr or ""
    self.m_targetCityLevel = tonumber(data.targetCityLevel or "0")
     
    self.m_isSkyCaravan = tonumber(data.isSkyCaravan or "0") --是否为天空战场战场
    self.m_caravanUuid = data.caravanUuid or "" --天空站长矿车或女神行军ID

    if data.territoryFight then
        self.m_territoryFlag = data.territoryFight or ""
        if data.territory then
            self.m_territoryType = data.building or ""
            local territory = data.territory
            if territory.name then
                self.m_territoryName = territory.name or ""
            else
                if territory.count then
                    if self.m_territoryType == "tower" then
                        self.m_territoryName = getLang("115312", territory.count)
                    elseif self.m_territoryType == "cannon" then
                        self.m_territoryName = getLang("164176", territory.count)
                    end
                else
                    if self.m_territoryType == "tower" then
                        self.m_territoryName = getLang("115312", 1)
                    elseif self.m_territoryType == "flag" then
                        self.m_territoryName = getLang("115534")
                    elseif self.m_territoryType == "minifort" then
                        self.m_territoryName = getLang("110142")
                    elseif self.m_territoryType == "cannon" then
                        self.m_territoryName = getLang("164147")
                    end
                end
            end


            self.m_territoryPic = territory.pic or ""
            self.m_territoryStat = tonumber(territory.stat or "-1")
            self.m_territoryAlAbbr = territory.allianceAbbr or ""
            self.updateTime = tonumber(territory.updateTime or "0") / 1000
            self.m_territoryLevel = tonumber(territory.level or "1")
        end
    else
        self.m_territoryFlag = ""
        self.m_territoryName = ""
        self.m_territoryPic = ""
        self.m_territoryStat = -1
        self.m_territoryAlAbbr = ""
        self.m_territoryCrashTime = 0
        self.m_territoryLevel = 1
        self.m_territoryType = ""
    end

    self.m_marchId = data.uuid or ""
    self.m_marchType = tonumber(data.mType or "0")
    self.m_reinfoceCount = tonumber(data.reinfoceCount or "0")
    self.m_reinforceMax = tonumber(data.reinforceMax or "0")
    self.m_marchTime = GlobalDataCtr.changeTime(tonumber(data.marchTime or "0") / 1000 or 0)

    self.m_createTime = GlobalDataCtr.changeTime(tonumber(data.createTime or "0") / 1000 or 0)
    self.m_concentrateEffect = tonumber(data.concentrateEffect or "0")
    if self.m_teamId == "" then
        if self.m_mySide == 1 then
            self.m_battleType = 0
        else
            self.m_battleType = 1
        end
    else
        if self.m_mySide == 1 then
            self.m_battleType = 2
        else
            self.m_battleType = 3
        end
    end

    if data.monsterCount then
        self.m_monsterCount = tonumber(data.monsterCount or "0")
        if self.m_monsterCount <= 1 then
            self.m_battleType = 1
        else
            self.m_battleType = 3
        end
    end
    
    -- self.m_member = data.member or {}
    -- self.m_reinforce = data.reinforce or {}
    self.m_member = {}
    for i, mem in pairs(data.member or {}) do
        local yuan = YuanJunInfoLua.new()
        yuan:parseInfo(mem)
        yuan.m_isLeader = self.m_attackUid == yuan.m_uid
        self.m_member[#self.m_member+1] = yuan
    end
    self.m_reinforce = {}
    for i, mem in pairs(data.reinforce or {}) do
        local yuan = YuanJunInfoLua.new()
        yuan:parseInfo(mem)
        self.m_reinforce[#self.m_reinforce+1] = yuan
    end


    self.m_monsterId = data.monsterId or ""
    self.m_IsSuperRally = tonumber(data.is or "0")
    self.m_serverId = tonumber(data.targetServerId or "-1")
    self.m_specialMass = 0;
    
    -- [awen-junyu] 获取自定义集结标志，和发起者兵种配比
    self.m_diyArm = {}
    self.m_isDiy = false
    if data.diy then
        self.m_isDiy = CCCommonUtilsForLua:isFunOpenByKey("arrange_arms") and data.diy == '1'
        if self.m_isDiy and data.diyarm then
            for i, obj in pairs(data.diyarm) do
                if obj.type and obj.num then
                    self.m_diyArm[tonumber(obj.type)] = tonumber(obj.num) / 100   
                end
            end
        end
    end
    -- 联盟求援
    self.m_isHelp = data.isHelp == "1"
    -- 士气集结
    self.m_atk_morale = tonumber(data.ak_morale_count or "0")
    self.m_def_morale = tonumber(data.rf_morale_count or "0")
    self.m_darkCiv = tonumber(data.darkCiv or "0")
    self.m_bossId = data.bossId or ""
    self.m_bossType = tonumber(data.bossType or "0")
    self.m_shieldSoldiersNum = 0
    self.m_shieldNum = 0

    self.m_opConfigId = data.opConfigId or ""
    if tonumber(self.m_targetType) == WorldCityType.NEUTRAL_OP and self.m_opConfigId ~= "" then
        local nwc = require("game.NewWorldNeural.NewWorldNeuralController").getInstance()
        self.m_targetName = nwc:mailTargetDisplayNameFromData({ opConfigId = self.m_opConfigId })
        local cfg = nwc:getBuildInfo(self.m_opConfigId)
        if cfg and cfg.pic and cfg.pic ~= "" then
            self.m_targetPic = cfg.pic .. ".png"
        end
    end
end

function AllianceTeamInfoLua:getAttackAllianceName()
    if self.m_attackAAbb ~= "" then
        return string.join("", "(", self.m_attackAAbb, ")")
    else
        return ""
    end
end

function AllianceTeamInfoLua:getTargetAllianceName()
    if self.m_targetAAbbr ~= "" then
        return string.join("", "(", self.m_targetAAbbr, ")")
    else
        return ""
    end
end

function AllianceTeamInfoLua:getWaitTime()
    return self.m_waitTime
end


function AllianceTeamInfoLua:getMarchTime()
    return self.m_marchTime
end



return AllianceTeamInfoLua