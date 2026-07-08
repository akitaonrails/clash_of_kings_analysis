--[[
    QuickEquipmentController_v2020
    一键切换控制类 - 2020版
]] 
local QuickEquipmentController_v2020 = class("QuickEquipmentController_v2020")

MsgGetQuickEquipmentInfo = "Msg_Get_Quick_Equipment_Info"

local json = require("CommonLib.dkjson")

local _instance = nil
function QuickEquipmentController_v2020.getInstance()
    if not _instance then
        _instance = QuickEquipmentController_v2020.new()
        _instance:initData()
    end
    return _instance
end

function QuickEquipmentController_v2020.purge()
    if _instance then
        _instance = nil
    end
end

function QuickEquipmentController_v2020:initData()
    self.settingList = {}
    self.v_groupData = {
        { title = getLang("173136") }, -- 攻击配置
        { title = getLang("173137") }, -- 防守配置
        { title = getLang("173138") }, -- 科技配置
        { title = getLang("173139") }, -- 城建配置
        { title = getLang("173140") }, -- 采集配置
        { title = getLang("173141") }, -- 训兵配置
        { title = getLang("173139") }, -- 城建配置
        { title = getLang("173140") }, -- 采集配置
        { title = getLang("173141") }, -- 训兵配置
    }

    if GlobalData:call("shared"):getProperty("serverType") == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
        self.v_groupData[3] =  { title = getLang("52133283") } -- 集结配置
    end

    self.v_vipLimitMin = nil
    self.v_groupPrice = {}

    self.equipAllList = {} -- 装备缓存
    self.m_magicWearInfo = {} -- 魔典

    self.firstPrompt = false
end

-- 设置item数据
function QuickEquipmentController_v2020:initConfig(dataConfig)
    CCLoadSprite:call("loadDynamicResourceByName", "EquipmentGem_face")
    -- if dataConfig then
    --     local item = dataConfig:objectForKey('user_onekey_reload_switch')
    --     if item then
    --         local data = dictToLuaTable(item)
    --         if data then
    --             -- k1 = 功能解锁所需VIP等级(5;10;15)
    --             local list = string.split(data.k1, ';')
    --             if list then
    --                 for i = 1, #list do
    --                     if self.v_groupData[i] == nil then
    --                         self.v_groupData[i] = {}
    --                     end

    --                     self.v_groupData[i].vipLv = tonumber(list[i]) or 1 
    --                     if self.v_vipLimitMin == nil or self.v_vipLimitMin > self.v_groupData[i].vipLv then
    --                         self.v_vipLimitMin = self.v_groupData[i].vipLv
    --                     end
    --                 end
    --             end
    --             -- k2 = 付费解锁所需金币(2000;3000;4000)
    --             self.v_groupPrice = string.split(data.k2, ';')
    --         end
    --     end
    -- end
end

-- 打开UI
function QuickEquipmentController_v2020:openUi( )
    if self.v_vipLimitMin and GlobalDataCtr.getPlayerVipLevel() < self.v_vipLimitMin then
        -- 173100=该功能将在您的VIP等级达到{0}后开启\n点击按钮立即前往提高VIP等级！
        local function confirm()
            local vipView = Drequire("game.Vip.VipDetailView"):create()
            PopupViewController:addPopupInView(vipView)
        end

        local view = YesNoDialog:show(getLang("173100", self.v_vipLimitMin), confirm)
        YesNoDialog:showCancelButton(view)
        return
    end 

    -- vip过期
    if GlobalDataCtr.getPlayerVipEndTime() < getWorldTime() then
        local function confirm()
            local vipView = Drequire("game.Vip.VipDetailView"):create()
            PopupViewController:addPopupInView(vipView)
        end

        -- 173101=您的VIP状态已过期，无法使用该功能
        local view = YesNoDialog:show(getLang("173101"), confirm)
        YesNoDialog:showCancelButton(view)
        return
    end

    if GlobalDataCtr.checkIsGreenServer() then
        local view = Drequire("game.QuickEquipment_v2020.QuickEquipmentMainView_Green"):create()
        PopupViewController:addPopupInView(view)
    else
        local view = Drequire("game.QuickEquipment_v2020.QuickEquipmentMainView_v2020"):create()
        PopupViewController:addPopupInView(view)
    end
end

-- 获得组数据
function QuickEquipmentController_v2020:getGroupData(index)
    if index then
        return self.v_groupData[index]
    end
    return self.v_groupData
end

-- 
function QuickEquipmentController_v2020:isCanChange(index)
    local data = self:getSettingList(index)
    if data == nil then
        LuaController:flyHint("", "", getLang("114110"))    --114110=加载中...
        return nil
    end

    if table_is_empty(data) then
        LuaController:flyHint("", "", getLang("9401046"))   --9401046=此组合尚未设置，暂时无法使用。请前往设置。
        return nil
    end

    if GeneralManager:call("getInstance"):call("checkSkillActivating", "603100") == true then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("167018"))    --167018=您已经激活了决斗技能，无法切换天赋，请您先取消决斗技能
        return false
    end
    
    return true
end

-- 设置当前界面数据,并初始化数据
function QuickEquipmentController_v2020:setCurIndex(index)
    self.m_curIndex = index
    self.changeList = {}
    self:getHeroList()
    self:initCurEquipData()
    self:initMagicWearInfo()
end

function QuickEquipmentController_v2020:initMagicWearInfo()
    self.m_magicWearInfo = {} -- 魔典
    for key, value in pairs(MagicManager.m_MagicWearInfo) do
        self.m_magicWearInfo[key] = {
            unLock  = value.unLock,
            index   = value.index,
            magicId = "",
        }
    end

    local magic = self:getSettingMagic()
    if magic then
        for key, value in pairs(magic) do
            if self.m_magicWearInfo[key] then
                self.m_magicWearInfo[key].magicId = value
            end
        end
    end
end

function QuickEquipmentController_v2020:getHeroList(refresh)
    if not self.heroList then
        local heros = HeroManager.getHeroInfo()
        self.heroList = {}
        self.heroIdTbl = {}

        for key, hero in pairs(heros) do
            if hero.obtain then
                local tbl = {
                    type = 1,
                    hero = hero,
                }
                tbl.hero.idNum = tonumber(hero.id)
                self.heroList[#self.heroList + 1] = tbl
                self.heroIdTbl[hero.id] = {}
            end
        end

        table.sort(self.heroList, function(a, b)
                return a.hero.idNum < b.hero.idNum
            end)

        table.insert(self.heroList, 1, {type = 0})
        self.heroIdTbl[SettingListPlayerId] = {}
    end

    return self.heroList
end

function QuickEquipmentController_v2020:getSettingList(index)
    if index then
        return self.settingList[index]
    else
        return self.settingList
    end
end

-- 购买栏位
function QuickEquipmentController_v2020:buyColumn(index)
    local cmd = Drequire("game.QuickEquipment_v2020.QuickEquipBuyCmd_v2020").create(index)
    cmd:send()
end

function QuickEquipmentController_v2020:getInfoListBack(tblAll)
    local newTbl = {}
    local loadData = tblAll and tblAll.loadData or {}
    local priceData = tblAll and tblAll.cost or {}
    self.v_groupPrice = {}
    self.settingList = {}

    for index, loadItem in ipairs(loadData) do
        local subData = loadItem.subData or {}
        local settingConfig = {
            index = loadItem.index,
            isUsed = loadItem.isUsed,
            comment = loadItem.comment,
            lordEquip = subData.lord_equip or { equips = {} },
            heroEquip = {},
            -- lordTalent = nil,
            -- knightTitle = nil,
        }

        if subData.hero_equip and subData.hero_equip.heroes then
            local heroes = subData.hero_equip.heroes
            for _, heroData in ipairs(heroes) do
                settingConfig.heroEquip[heroData.heroId] = heroData
            end
        end

        if subData.load_talent and subData.load_talent.talentIndex then
            settingConfig.lordTalent = tonumber(subData.load_talent.talentIndex)
        end

        if subData.knight_title and subData.knight_title.knightTitle then
            settingConfig.knightTitle = subData.knight_title.knightTitle 
        end

        if subData.defend_dragon and subData.defend_dragon.dragonUuid then
            settingConfig.dragonUuid = subData.defend_dragon.dragonUuid
        end

        if subData.defend_dragon and subData.defend_dragon.garrisonDragonUuid then
            settingConfig.garrisonDragonUuid = subData.defend_dragon.garrisonDragonUuid
        end

        if subData.formation and subData.formation.formationPage then
            settingConfig.formationPage = subData.formation.formationPage
        end
         
        if subData.tactics and subData.tactics.tacticsUid and  subData.tactics.tacticsUid ~= "" then
            settingConfig.tacticsUid = subData.tactics.tacticsUid
        end

        if subData.magic and subData.magic.skills then
            settingConfig.magicSkills = {}
            for _, skill in ipairs(subData.magic.skills) do
                settingConfig.magicSkills[tonumber(skill.position)] = skill.skillId
            end
        end

        if subData.miracle_buff and subData.miracle_buff.miracleLevel then
            settingConfig.wunder = tonumber(subData.miracle_buff.miracleLevel)
        end

        if subData.crown and subData.crown.crownId then
            settingConfig.crownId = tostring(subData.crown.crownId)
        end

        dump(subData,"getInfoListBack-subData")

        table.insert(self.settingList, settingConfig)
    end
    
    -- 【awen】获取组名
    for i, v in ipairs(self.settingList) do
        if string.len(v.comment) > 0 then
            if self.v_groupData[i] == nil then
                self.v_groupData[i] = {}
            end
            self.v_groupData[i].title = v.comment
        end
    end
    
    for index, value in ipairs(priceData) do
        table.insert(self.v_groupPrice, atoi(value))
        self.v_groupData[index].vipLv = 0
    end
    -- 修正数量
    local localNum = #self.v_groupData
    local serverNum = #priceData
    for i = serverNum+1, localNum do
        self.v_groupData[i] = nil
    end

    CCSafeNotificationCenter:call("postNotification", "QuickEquipmentMainView_v2020:initScrollView")
    if CCCommonUtilsForLua:isFunOpenByKey("QuickSwitchEquipmentLayer_v2021") then
        CCSafeNotificationCenter:postNotification("QuickSwitchEquipmentLayer_v2021:updateView")
    end
end

function QuickEquipmentController_v2020:addNewSettingConfig(index)
    if self.settingList[index] then
        return
    end
    
    self.settingList[index] = {
        index = index,
        isUsed = "0",
        comment = "",
        lordEquip = { equips = {} },
        heroEquip = {},
    }
end

-- 拉取数据
function QuickEquipmentController_v2020:initSettingListData()
    self.heroList = nil
    -- 保存技能列表数据，用于比较变动
    self.settingCloneList = {}

    self.knightStoneList = nil
    self:getKnightInfoData()

    local cmd = Drequire("game.QuickEquipment_v2020.QuickEquipGetDataCmd_v2020").create()
    cmd:send()
end

-- 切换
function QuickEquipmentController_v2020:startReloadInfo(index, externFunc)
    local function confirm() 
        local cmd = Drequire("game.QuickEquipment_v2020.QuickEquipReloadInfo_v2020").create(index, externFunc)
        cmd:send()
    end

    self:checkConflict(confirm, index)
end

function QuickEquipmentController_v2020:checkConflict(confirm, index)
    local lordEquips = self:getLordEquip(index)
    if lordEquips then
        local showConfirm = false
        for _, uuid in ipairs(lordEquips.equips) do
            local equipData = EquipmentController:call("getMyEquipInfoByUuid", uuid)
            if equipData then
                local m_on = equipData:call("getBeOn")
                local heroId = equipData:call("getHeroId")
                if m_on and heroId ~= "" then
                    showConfirm = true
                    break
                end
            end
        end

        if showConfirm then
            YesNoDialog:call("showYesNoFun", getLang("663489"), nil, getLang("cancel_btn_label"), cc.CallFunc:create(confirm), getLang("confirm"))
        else
            confirm()
        end
    else
        confirm()
    end
end

function QuickEquipmentController_v2020:retStartReloadInfo(reloadData, index, externFunc)
    if reloadData.errorData then
        local errorData = reloadData.errorData
        local errorCauseCode = tonumber(errorData.errorCauseCode)
        local function getName()
            local name = ""
            if errorData.from == "HERO_EQUIP" then
                name = CCCommonUtilsForLua:call("getNameById", tostring(errorData.heroId))
            else
                name = getLang("169702")    --169702=领主
            end
            return name
        end

        local text = nil
        if errorCauseCode == 0 then
            text = getLang("9440437", getName())    --9440437=您的龙语设置有误，请更改设置后再切换。
        elseif errorCauseCode == 1 then
            -- 装备
            text = getLang("9440437", getName())    --9440437=您的{0}装备设置有误，请更改设置后再切换。
        elseif errorCauseCode == 2 then
            -- 天赋
            text = getLang("9440438", getName())    --9440438=您的{0}天赋设置有误，请更改设置后再切换。
        elseif errorCauseCode == 3 then
            -- 龙语问题
            text = getLang("9440439")               --9440439=您的龙语设置有误，请更改设置后再切换。
        elseif errorCauseCode == 4 then
            text = getLang("52034838")              --52034838=您的驻守龙设置有误，请更改设置后再切换
        elseif errorCauseCode == 5 then
            text = getLang("52034839")              --52034839=您的阵法设置有误，请更改设置后再切换
        elseif errorCauseCode == 12 then
            text = getLang("52034837")              --52034837=一键切换失败，请检查您的设置
        else
            text = getLang("52034837")              --52034837=一键切换失败，请检查您的设置
        end
        LuaController:flyHint("", "", text)
        return
    elseif reloadData.errorCode then
        LuaController:flyHint("", "", getLang("52034837")) --52034837=一键切换失败，请检查您的设置
        return
    end

    local group = self:getGroupData(index)
    local tip = getLang("105276")                  --105276=切换成功
    if group then
        tip = getLang("660504", group.title)      --660504=已切换至 {0}
    end
    LuaController:flyHint("", "", tip)

    -- 切换成功再刷新数据
    if externFunc then
        externFunc()
    end

    CCSafeNotificationCenter:postNotification("QuickSwitchEquipmentLayer_v2020:setSelect")
    
    local settingConfig = self.settingList[index]
    local changeHero = {}
    local lordRet = reloadData.lord_equip_ret
    if lordRet and lordRet.isChange == "1" then
        changeHero[SettingListPlayerId] = lordRet.equipIds
    end

    local heroRet = reloadData.hero_equip_ret
    if heroRet and heroRet.isChange == "1" then
        local heroEquipArr = reloadData.hero_equip_ret.heroes or {}
        for heroId, heroEquips in pairs(heroEquipArr) do
            changeHero[heroId] = heroEquips.equipIds
        end
    end

    -- 先把相关英雄的装备全部卸下
    for i = 1, 7 do
        local idList = EquipmentController:call("FindEquipmentsByType", i - 1)
        local newTbl = {}
        for index, key in pairs(idList) do
            local equipData = EquipmentController:call("getMyEquipInfoByUuid",key)
            local m_on = equipData:call("getBeOn")
            if m_on then
                local heroId = equipData:call("getHeroId")
                if heroId == "" then
                    heroId = SettingListPlayerId
                end

                -- 新版本 如果部位相同，则脱下，否则不脱下
                if changeHero[heroId] then
                    -- 获取装备部位
                    local nowSite = equipData:call("getSite")
                    for _, uuid in ipairs(changeHero[heroId]) do
                        if uuid ~= "" and uuid ~= key then
                            local changeEquipData = EquipmentController:call("getMyEquipInfoByUuid", uuid)
                            if changeEquipData and changeEquipData:call("getSite") == nowSite then
                                equipData:call("setBeOn", false)
                            end
                        end
                    end
                end
            end
        end
    end

    -- 把相关英雄装备再次穿戴
    for id, equipArr in pairs(changeHero) do
        for _, uuid in ipairs(equipArr) do
            if uuid ~= "" then
                local equipData = EquipmentController:call("getMyEquipInfoByUuid", uuid)
                if equipData then
                    equipData:call("setBeOn", true)
                    local heroId = id == SettingListPlayerId and "" or id
                    equipData:call("setHeroId", heroId)
                end
            end
        end
    end

    -- 进行装备作用号刷新
    EquipmentController:call("getInstance"):call("MakeEffectValue")

    -- 更新装备信息


    -- 龙韵石切换
    -- 组装模拟数据
    local knightRet = reloadData.knight_title_ret
    local knightTitle = settingConfig.knightTitle
    if knightRet and knightRet.isChange == "1" and knightTitle then
        local newKid = tonumber(knightTitle)
        if newKid then
            local knightInstance = KnightTitleController:call("getInstance")
            -- 计算数量是否满足 ，不满足则不切换
            local kInfo = knightInstance:call("getKnightInfoById", newKid)
            -- 上古 已经激活过 无需再激活
            if kInfo then
                if 2 == kInfo:call("getType") and kInfo:call("getBeUnlocked") then
                    local tbl = {knightId = tostring(newKid)}
                    local dict = luaToDict(tbl)
                    knightInstance:call("retPutOnKnightTitle", dict)
                else
                    local bedgeIdVec = kInfo:getProperty("mateVec")
                    local needNum, haveNum = QuickEquipmentController_v2020.getInstance():calculateBedgeNum(bedgeIdVec)
                    if haveNum >= needNum then
                        local curKid = knightInstance:call("getCurrentOnId")
                        if curKid ~= newKid then
                            local tbl = {knightId = tostring(newKid)}
                            local dict = luaToDict(tbl)
                            knightInstance:call("retPutOnKnightTitle", dict)
                        end
                    end
                end
            end
        end
    end
    
    -- 切换龙
    local dragonRet = reloadData.defend_dragon_ret
    if dragonRet  then
        local dragonInfo1 = nil
        local dragonInfo2 = nil
        if not string.isNilOrEmpty(dragonRet.dragonUuid ) then
            dragonInfo1 = DragonController:call("getDragonInfoByUuid", tostring(dragonRet.dragonUuid))
        end
        if not string.isNilOrEmpty(dragonRet.garrisonDragonUuid ) then
            dragonInfo2 = DragonController:call("getDragonInfoByUuid", tostring(dragonRet.garrisonDragonUuid))
        end

        local isGarrison = false -- 护城龙切换状态
        local isZhuShou = false -- 驻守龙切换状态
        isGarrison = dragonRet.isChangeGarrison == "1"
        isZhuShou = dragonRet.isChangeDragon == "1"

        local isCancelDragon = dragonRet.isCancelDragon == "1"
        local isCancelGarrison = dragonRet.isCancelGarrison == "1"
        -- if dragonRet.isChange == "1" then
        --     if dragonInfo1 then
        --         isZhuShou = true
        --         if dragonRet.warn and not string.isNilOrEmpty(dragonRet.warn.warnCode) then
        --             isZhuShou = false
        --         end
        --     end
        --     if dragonInfo2 then
        --         isGarrison = true
        --     end
        -- else
        --     if dragonInfo1 and not dragonInfo1:call("getInMarch") then
        --         isZhuShou = true
        --     end
        --     if dragonInfo2 and not dragonInfo2:call("getInMarch") then
        --         isGarrison = true
        --     end
        -- end

        --处理一下护城龙 
        if isCancelGarrison then -- 取消龙
            local dragons = DragonController:call("getDragonVector")
            for index, value in ipairs(dragons) do
                if value:call("getUseFlag") == 1 and  value:call("getBuildingUuid") ~= "" then 
                    value:call("setUseFlag", 0)
                    value:call("setBuildingUuid", "")
                end
            end
        else
            if not string.isNilOrEmpty(dragonRet.garrisonDragonUuid) and isGarrison then 
                local dragons = DragonController:call("getDragonVector")
                for index, value in ipairs(dragons) do
                    if value:call("getUseFlag") == 1 and  value:call("getBuildingUuid") ~= "" then 
                        value:call("setUseFlag", 0)
                        value:call("setBuildingUuid", "")
                    end
                end
                for index, value in ipairs(dragons) do
                    if value:call("getUuid") == dragonRet.garrisonDragonUuid then 
                        value:call("setUseFlag", 1)
                        local buildInfo = FunBuildController:call("getFunbuildForLua", 419000001)
                        value:call("setBuildingUuid", buildInfo:getProperty("uuid"))
                    end
                end
                settingConfig.garrisonDragonUuid = dragonRet.garrisonDragonUuid
            end    
        end
        
        -- 处理驻守龙
        if isCancelDragon then -- 取消龙
            local dragonInfo = DragonController:call("getActiveDragonInfo")
            if dragonInfo then
                dragonInfo:call("setUseFlag", 0)
            end
        else
            if not string.isNilOrEmpty(dragonRet.dragonUuid) and isZhuShou then
                local oldUseUuid = nil
                local dragonInfo = DragonController:call("getActiveDragonInfo")
                if dragonInfo then
                    oldUseUuid = dragonInfo:call("getUuid")
                end
        
                local params = {
                    oldUseUuid = oldUseUuid,
                    newUseUuid = dragonRet.dragonUuid,
                }
                
                local dict = luaTableToDict(params)
                DragonController:call("updateActiveDragonInfo", dict)
                settingConfig.dragonUuid = dragonRet.dragonUuid
    
                if oldUseUuid == dragonRet.garrisonDragonUuid 
                and dragonInfo then 
                    dragonInfo:call("setUseFlag", 1)
                end
            end
        end

        local tip = ""
        if not isGarrison and not isZhuShou then
            if dragonInfo1 and dragonInfo2 then
                tip = getLang("52512879", getLang(dragonInfo1:call("getName")), getLang(dragonInfo2:call("getName")))
            elseif dragonInfo1 then
                tip = getLang("52512878", getLang(dragonInfo1:call("getName")))
            elseif dragonInfo2 then
                tip = getLang("52512877", getLang(dragonInfo2:call("getName")))
            end
        elseif not isZhuShou then 
            if dragonInfo1 then
                tip = getLang("52512878", getLang(dragonInfo1:call("getName")))
            end
        elseif not isGarrison then 
            if dragonInfo2 then
                tip = getLang("52512877", getLang(dragonInfo2:call("getName")))
            end
        end

        if tip ~= "" then
            LuaController:flyHint("", "", tip)
        end
        
        CCSafeNotificationCenter:postNotification("msg_dragon_active_changed")
        CCSafeNotificationCenter:call("postNotification", "msg_dragon_refresh_view")
        CCSafeNotificationCenter:call("postNotification", "UpdateGarrisonDragonState")
    end

    -- 天赋更新
    local talentRet = reloadData.load_talent_ret
    if talentRet and talentRet.isChange == "1" and talentRet.talentIndex then
        local skillIndex = atoi(talentRet.talentIndex)
        if skillIndex > 0 then
            settingConfig.lordTalent = skillIndex

            -- 切换领主天赋页
            local mapSG = GlobalData:call("shared"):getProperty("generals")    -- map<string,GeneralInfo>
            local info = table.firstvalue(mapSG)    -- GeneralInfo
            info:setProperty("curMapIdx", skillIndex-1)

            -- 切换天赋后刷新数据
            GeneralManager:call("resetGeneralSkillEffectValue")
            GeneralManager:call("resetSkillCDMap")
        end
    end

    -- 阵法
    local formationRet = reloadData.formation_ret
    if formationRet and formationRet.isChange == "1" and formationRet.formationPage then
        local bagModel = FormationTrainCtr.getInstance():getBagModel()
        local defence = tonumber(formationRet.formationPage)
        bagModel:setPageDefence(defence)
        -- gNotifierCenter:trigger(Events.FormationTrainDefence, defence)
    end

    local magicRet = reloadData.magic_ret
    -- 魔法学院
	if magicRet and magicRet.isChange == "1" and isMagicBookOpen() then
		MagicManager.getSkillInfoFromServer()
    end
    
    -- 神器
    local crownRet = reloadData.crown_ret
    if crownRet and crownRet.isChange == "1" then
        local crownId = crownRet.crownId
        local CrownManager = require("game.crown.CrownManager")
        for index, value in ipairs(CrownManager.crown_list) do
            value.state = crownId == value.crownId and "1" or "0"
        end

        if CrownManager.isOpenDominion() then
            local dCfg = CrownManager.getDominionDataByCrownId(crownId)
            local temp = {}
            for k,v in pairs(CrownManager.domini_list) do    
                if not table.isNilOrEmpty(dCfg) and v.dominionId == dCfg.id then
                    v.state = CrownManager.DominionType.MAIN
                else
                    v.state = (tonumber(v.state)>=3) and CrownManager.DominionType.UNLOCK or v.state
                end
            end
            -- dump(CrownManager.domini_list, "QuickEquipment domini_list")
        end
    end

    -- 奇迹光耀
    local wunderRet = reloadData.miracle_buff_ret
    if wunderRet and wunderRet.isChange == "1" and wunderRet.miracleLevel then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        playerInfo:setProperty("nMiracleBuffLevel", atoi(wunderRet.miracleLevel))
        FangJianBeiEffectMgr.getInstance():updateEffect()
    end
end

function QuickEquipmentController_v2020:getEquipData()
    return self.equipData
end

-- equipAllList 改为缓存，避免频繁生成，initView时调用一次即可
function QuickEquipmentController_v2020:initEquipDataV2()
    local count = 0
    self.equipAllList = {}
    self.equipData = {}
    local callback = function (equipInfo)
        local realIndex = equipInfo:call("getSite") + 1
        if not self.equipData[realIndex] then
            self.equipData[realIndex] = {}
        end

        local equipData = self.equipData[realIndex]
        count = count + 1
        local universal = tonumber(equipInfo:call("getUniversal")) or 0   --非套装
        if universal ~= 1 then
            local tbl = {}
            tbl.equipData = equipInfo
            tbl.level = tonumber(equipInfo:call("getLevel"))
            tbl.isSuit = equipInfo:call("isSuitEquip")
            tbl.isHero = equipInfo:call("isHeroEquip")
            tbl.site = equipInfo:call("getSite")
            tbl.m_on = false
            tbl.m_heroId = ""
            local key = equipInfo:call("getUuid")
            equipData[key] = tbl
            self.equipAllList[key] = tbl
        end
    end

    local handler = luaRegisterHandler(callback)
    EquipmentController:call("dumpMyEquipsForLua", handler)
end

function QuickEquipmentController_v2020:getLordEquip(index)
    if self.settingList[index] then
        return self.settingList[index].lordEquip
    end

    return nil
end

function QuickEquipmentController_v2020:getHeroEquip(index, heroId)
    if self.settingList[index] then
        local heroEquip = self.settingList[index].heroEquip
        if heroId then
            if not heroEquip[heroId] then
                heroEquip[heroId] = { heroId = heroId, equips = {} }
            end
            return heroEquip[heroId]
        else
            return heroEquip
        end
    end

    return nil
end


function QuickEquipmentController_v2020:initCurEquipData()
    local curSetting = self.settingList[self.m_curIndex]

    -- 重置状态
    for key, value in pairs(self.equipAllList) do
        value.m_on = false
        value.m_heroId = ""
    end
    
    local hasError = false
    local lordEquips = self:getLordEquip(self.m_curIndex)
    if lordEquips then
        for index = #lordEquips.equips, 1, -1 do
            local equipId = lordEquips.equips[index]
            if equipId ~= "" then
                if self.equipAllList[equipId] and self.equipAllList[equipId] then
                    self.equipAllList[equipId].m_on = true
                    self.equipAllList[equipId].m_heroId = SettingListPlayerId
                else
                    -- 有装备不存在
                    if EquipmentController:call("getMyEquipInfoByUuid", equipId) == nil then
                        table.remove(lordEquips.equips, index)
                    end
                    hasError = true
                end
            end
        end
    end

    local heroEquips = self:getHeroEquip(self.m_curIndex)
    if heroEquips then
        for heroId, info in pairs(heroEquips) do
            for index = #info.equips, 1, -1 do
                local equipId = info.equips[index]
                if equipId ~= "" then
                    if self.equipAllList[equipId] and self.equipAllList[equipId] then
                        self.equipAllList[equipId].m_on = true
                        self.equipAllList[equipId].m_heroId = heroId
                    else
                        -- 有装备不存在
                        if EquipmentController:call("getMyEquipInfoByUuid", equipId) == nil then
                            table.remove(info.equips, index)
                        end
                        hasError = true
                    end
                end
            end
        end
    end

    if hasError then
        self:saveSettingData()
    end
end

function QuickEquipmentController_v2020:saveEquipItemData()
    local data = {}
    for eType, equipList in pairs(self.equipData) do
        for key, equip in pairs(equipList) do
            if equip.m_on then
                local heroId = equip.m_heroId
                if not data[heroId] then
                    data[heroId] = {tostring(key)}
                else
                    table.insert(data[heroId], tostring(key))
                end
            end
        end
    end

    -- 当前选中数据
    local lordEquips = self:getLordEquip(self.m_curIndex)
    local heroEquips = self:getHeroEquip(self.m_curIndex)

    -- 根据英雄列表整理数据
    for heroId, _ in pairs(self.heroIdTbl) do
        local heroData = data[heroId]
        if heroId == SettingListPlayerId then
            if heroData and #heroData == #lordEquips.equips then 
                local allTheSame = true
                for index, value in ipairs(heroData) do
                    if value ~= lordEquips.equips[index] then
                        allTheSame = false
                        break
                    end
                end
            
                if not allTheSame then
                    lordEquips.equips = data[heroId]
                    self.heroIdTbl[heroId].equipChagne = true
                end
            else
                lordEquips.equips = data[heroId]
                self.heroIdTbl[heroId].equipChagne = true
            end
        else
            if not heroEquips[heroId] or not heroEquips[heroId].equips then
                heroEquips[heroId] = { equips = {} }
            end

            local tempEquips = heroEquips[heroId]
            if heroData and #heroData == #tempEquips.equips then 
                local allTheSame = true
                for index, value in ipairs(heroData) do
                    if value ~= tempEquips.equips[index] then
                        allTheSame = false
                        break
                    end
                end
            
                if not allTheSame then
                    tempEquips.equips = data[heroId]
                    self.heroIdTbl[heroId].equipChagne = true
                end
            else
                tempEquips.equips = data[heroId]
                self.heroIdTbl[heroId].equipChagne = true
            end
        end
    end
end

function QuickEquipmentController_v2020:saveTalentData(heroId, skillIndex)
    local newTbl = { load_talent_cli = { talentIndex = skillIndex } }
    local dict = luaToDictAutoConvert(newTbl)
    
    local function callback()
        local settingConfig = self.settingList[self.m_curIndex]
        settingConfig.lordTalent = atoi(skillIndex)
    end

    local cmd = Drequire("game.QuickEquipment_v2020.QuickEquipSetDataCmd_v2020").create(self.m_curIndex, dict, callback)
    cmd:send()
end

function QuickEquipmentController_v2020:saveCrownData(crownId)
    local newTbl = { crown_cli = { crownId = tonumber(crownId) } } 
    local dict = luaToDictAutoConvert(newTbl)
    
    local function callback()
        local settingConfig = self.settingList[self.m_curIndex]
        settingConfig.crownId = crownId
    end

    local cmd = Drequire("game.QuickEquipment_v2020.QuickEquipSetDataCmd_v2020").create(self.m_curIndex, dict, callback)
    cmd:send()
end

function QuickEquipmentController_v2020:saveHeroEquipData(changedHero)
    local heroEquipData = {}
    for eType, equipList in pairs(self.equipData) do
        for key, equip in pairs(equipList) do
            if equip.m_on and changedHero[equip.m_heroId] then
                if not heroEquipData[equip.m_heroId] then
                    heroEquipData[equip.m_heroId] = {}
                end
                table.insert(heroEquipData[equip.m_heroId], tostring(key))
            end
        end
    end

    local newTbl = {}
    for heroId, _ in pairs(changedHero) do
        local heroData = heroEquipData[heroId]
        if heroId == SettingListPlayerId then
            local lordEquips = self:getLordEquip(self.m_curIndex)
            if heroData and #heroData == #lordEquips.equips then 
                local allTheSame = true
                for index, value in ipairs(heroData) do
                    if value ~= lordEquips.equips[index] then
                        allTheSame = false
                        break
                    end
                end
            
                if not allTheSame then
                    lordEquips.equips = heroData or {}
                    -- self.heroIdTbl[heroId].equipChagne = true
                end
            else
                lordEquips.equips = heroData or {}
                -- self.heroIdTbl[heroId].equipChagne = true
            end
    
            if not newTbl.lord_equip_cli then
                newTbl.lord_equip_cli = { equips = {} }
            end
            newTbl.lord_equip_cli.equips = lordEquips.equips or {}
            newTbl.lord_equip_cli.equips.forceToArray = #newTbl.lord_equip_cli.equips == 0 or nil
        else
            local heroEquips = self:getHeroEquip(self.m_curIndex)
            if not heroEquips[heroId] or not heroEquips[heroId].equips then
                heroEquips[heroId] = { equips = {} }
            end
    
            local tempEquips = heroEquips[heroId]
            if heroData and #heroData == #tempEquips.equips then 
                local allTheSame = true
                for index, value in ipairs(heroData) do
                    if value ~= tempEquips.equips[index] then
                        allTheSame = false
                        break
                    end
                end
            
                if not allTheSame then
                    tempEquips.equips = heroData
                    -- self.heroIdTbl[heroId].equipChagne = true
                end
            else
                tempEquips.equips = heroData or {}
                -- self.heroIdTbl[heroId].equipChagne = true
            end
            
            if not newTbl.hero_equip_cli then
                newTbl.hero_equip_cli = { heroes = {} }
            end
    
            local tempData = {
                heroId = heroId,
                equips = heroEquips[heroId].equips or {},
            }
            tempData.equips.forceToArray = #tempData.equips == 0 or nil
            table.insert(newTbl.hero_equip_cli.heroes, tempData)
        end
    end

    local dict = luaToDictAutoConvert(newTbl)
    local cmd = Drequire("game.QuickEquipment_v2020.QuickEquipSetDataCmd_v2020").create(self.m_curIndex, dict)
    cmd:send()
end

function QuickEquipmentController_v2020:saveSettingData()
    local lordEquips = self:getLordEquip(self.m_curIndex)
    local heroEquips = self:getHeroEquip(self.m_curIndex)

    local newTbl = {}
    -- 根据变化列表组装数据
    local findLord = false
    for heroId, changeTbl in pairs(self.heroIdTbl) do
        if heroId == SettingListPlayerId then
            if lordEquips.equips then
                if not newTbl.lord_equip_cli then
                    newTbl.lord_equip_cli = { equips = {} }
                end
    
                newTbl.lord_equip_cli.equips = lordEquips.equips
                newTbl.lord_equip_cli.equips.forceToArray = #newTbl.lord_equip_cli.equips == 0 or nil
            end
        else
            if heroEquips[heroId] and heroEquips[heroId].equips then
                if not newTbl.hero_equip_cli then
                    newTbl.hero_equip_cli = { heroes = {} }
                end    

                local tempData = {
                    heroId = heroId,
                    equips = heroEquips[heroId].equips or {},
                }
                tempData.equips.forceToArray = #tempData.equips == 0 or nil
                table.insert(newTbl.hero_equip_cli.heroes, tempData)
            end
        end
    end

    local dict = luaToDictAutoConvert(newTbl)
    local cmd = Drequire("game.QuickEquipment_v2020.QuickEquipSetDataCmd_v2020").create(self.m_curIndex, dict)
    cmd:send()
end

function QuickEquipmentController_v2020:getSettingKnightData()
    local settingConfig = self.settingList[self.m_curIndex]
    return settingConfig.knightTitle
end

-- 获取当前配置下所选的天赋页
function QuickEquipmentController_v2020:getSettingSkillIndex()
    local settingConfig = self.settingList[self.m_curIndex]
    return atoi(settingConfig.lordTalent)
end

-- 获取当前配置下所选的天赋页
function QuickEquipmentController_v2020:getSettingFormation()
    local settingConfig = self.settingList[self.m_curIndex]
    return atoi(settingConfig.formationPage)
end

function QuickEquipmentController_v2020:getSettingTacticsUid()
    local settingConfig = self.settingList[self.m_curIndex]
    return settingConfig.tacticsUid
end


-- 获取当前配置下所选的魔法
function QuickEquipmentController_v2020:getSettingMagic()
    local settingConfig = self.settingList[self.m_curIndex]
    return settingConfig.magicSkills
end

-- 获取当前配置下所选的奇迹光耀
function QuickEquipmentController_v2020:getSettingWunder()
    local settingConfig = self.settingList[self.m_curIndex]
    return settingConfig.wunder or 0
end

-- 获取当前配置下所选的神器
function QuickEquipmentController_v2020:getSettingCrownId()
    local settingList = self.settingList[self.m_curIndex]
    return settingList.crownId or ""
end

-- 获取自身的龙玉石列表数据
function QuickEquipmentController_v2020:getKnightInfoData()
    if not self.knightStoneList then
        self.knightStoneList = {}
        self.knightIdList = {}
        -- 获取全部可用龙韵石
        if CCCommonUtilsForLua:isFunOpenByKey("new_dragon_words") then
            return self:getKnightInfoDataNew()
        end
        local m_curList = KnightTitleController:call("getShowKnightListRank")
        local knightIds = {}    -- 可用id列表
        local stoneList = {}    -- 可用石头列表
        local classOpenVec = {}
        
        local function checkHasStone(id)
            if stoneList[id] == nil then
                local info = ToolController:call("getToolInfoByIdForLua", id)
                if info:call("getCNT") > 0 then
                    stoneList[id] = true
                else
                    stoneList[id] = false
                end
            end

            return stoneList[id]
        end
        local knightInstance = KnightTitleController:call("getInstance")
        for i = 1, #m_curList do            -- 阶 列表
            local tbl = {}
            tbl.rank = m_curList[i]
            tbl.dataList = {}
            tbl.openState = false
            --todo
            local knightIds = KnightTitleController:call("getShowKnightIdsByRank", tbl.rank)
            
            for index, kid in pairs(knightIds) do           -- 该阶龙语列表
                local kInfo = knightInstance:call("getKnightInfoById", kid)
                if kInfo then
                    local _type = kInfo:call("getType")   -- 1、普通，2、上古， 3限时
                    if _type == 3 then
                    elseif _type == 2 then
                        -- 限时 或者 未激活的上古 不予显示
                        if kInfo:call("getBeUnlocked") then
                            local tmp = {}
                            local bedgeIdVec = kInfo:getProperty("mateVec")    -- 需求的组合列表
                            tmp.bedgeIdVec = bedgeIdVec
                            tmp.knightId = kid
                            tmp.type = _type
                            tmp.isUnlocked = true
                            tbl.dataList[#tbl.dataList + 1] = tmp

                            -- 增加一个kid的索引表，方便查询
                            self.knightIdList[kid] = tmp
                        end
                    elseif kInfo:call("isBuildLvConditionOkToUnlock") then
                        local bedgeIdVec = kInfo:getProperty("mateVec")    -- 需求的组合列表
                        -- local has = true
                        -- for _, id in pairs(bedgeIdVec) do       -- 需求龙韵石列表
                        --     if checkHasStone(id) == false then
                        --         has = false
                        --         break
                        --     end
                        -- end

                        local tmp = {}
                        tmp.bedgeIdVec = bedgeIdVec
                        tmp.knightId = kid
                        tmp.type = _type
                        tbl.dataList[#tbl.dataList + 1] = tmp

                        -- 增加一个kid的索引表，方便查询
                        self.knightIdList[kid] = tmp
                    end
                end
            end
            self.knightStoneList[#self.knightStoneList + 1] = tbl
        end
    end

    return self.knightStoneList, self.knightIdList
end
-- 获取自身的龙玉石列表数据
function QuickEquipmentController_v2020:getKnightInfoDataNew()
    
    local knightIds = {}    -- 可用id列表
    local stoneList = {}    -- 可用石头列表
    local classOpenVec = {}

    local knightInstance = KnightTitleController:call("getInstance")

    local rankVec = KnightTitleController:call("getShowKnightListRankNew")
    for key, v in pairs(rankVec) do
        self.knightStoneList[key] = {}
        local m_curList = string.split(v,";")
        for i = 1, #m_curList do            -- 阶 列表
            local tbl = {}
            tbl.rank = tonumber(m_curList[i])
            tbl.group = key
            tbl.dataList = {}
            tbl.openState = false
            --todo
            local knightIds = KnightTitleController:call("getShowKnightIdsByRankNew",key, tonumber(tbl.rank))
            
            for index, kid in pairs(knightIds) do           -- 该阶龙语列表
                local kInfo = knightInstance:call("getKnightInfoById", tonumber(kid))
                if kInfo then
                    local _type = kInfo:call("getType")   -- 1、普通，2、上古， 3限时
                    if _type == 3 then
                    elseif _type == 2 then
                        -- 限时 或者 未激活的上古 不予显示
                        if kInfo:call("getBeUnlocked") then
                            local tmp = {}
                            local bedgeIdVec = kInfo:getProperty("mateVec")    -- 需求的组合列表
                            tmp.bedgeIdVec = bedgeIdVec
                            tmp.knightId = tonumber(kid)
                            tmp.type = _type
                            tmp.isUnlocked = true
                            tbl.dataList[#tbl.dataList + 1] = tmp
    
                            -- 增加一个kid的索引表，方便查询
                            self.knightIdList[tonumber(kid)] = tmp
                        end
                    elseif kInfo:call("isBuildLvConditionOkToUnlock") then
                        local bedgeIdVec = kInfo:getProperty("mateVec")    -- 需求的组合列表
                        -- local has = true
                        -- for _, id in pairs(bedgeIdVec) do       -- 需求龙韵石列表
                        --     if checkHasStone(id) == false then
                        --         has = false
                        --         break
                        --     end
                        -- end
    
                        local tmp = {}
                        tmp.bedgeIdVec = bedgeIdVec
                        tmp.knightId = tonumber(kid)
                        tmp.type = _type
                        tbl.dataList[#tbl.dataList + 1] = tmp
    
                        -- 增加一个kid的索引表，方便查询
                        self.knightIdList[tonumber(kid)] = tmp
                    end
                end
            end
            self.knightStoneList[key][#self.knightStoneList[key] + 1] = tbl
        end
    
    end
 
   
    return self.knightStoneList, self.knightIdList
end
function QuickEquipmentController_v2020:saveKnightData(knightId)
    local newTbl = { knight_title_cli = { knightTitle = tostring(knightId) } }
    local dict = luaToDictAutoConvert(newTbl)
    
    local function callback()
        local settingConfig = self.settingList[self.m_curIndex]
        settingConfig.knightTitle = tostring(knightId)
    end

    local cmd = Drequire("game.QuickEquipment_v2020.QuickEquipSetDataCmd_v2020").create(self.m_curIndex, dict, callback)
    cmd:send()
end

function QuickEquipmentController_v2020:getSettingDragonData()
    local settingConfig = self.settingList[self.m_curIndex]
    return settingConfig.dragonUuid or ""
end

function QuickEquipmentController_v2020:getSettingBuildDragonData()
    local settingConfig = self.settingList[self.m_curIndex]
    return settingConfig.garrisonDragonUuid or ""
end

function QuickEquipmentController_v2020:saveDragonData(dragonId)
    local newTbl = { defend_dragon_cli = { dragonUuid = tostring(dragonId) or "" } }
    local dict = luaToDictAutoConvert(newTbl)
    
    local function callback()
        local settingConfig = self.settingList[self.m_curIndex]
        settingConfig.dragonUuid = tostring(dragonId)
    end

    local cmd = Drequire("game.QuickEquipment_v2020.QuickEquipSetDataCmd_v2020").create(self.m_curIndex, dict, callback)
    cmd:send()
end

function QuickEquipmentController_v2020:saveBuildDragonData(dragonId, garrisonDragonUuid)
    local newTbl = { defend_dragon_cli = { dragonUuid = tostring(dragonId) or "", garrisonDragonUuid = tostring(garrisonDragonUuid) or "" } }
    local dict = luaToDictAutoConvert(newTbl)
    
    local function callback()
        local settingConfig = self.settingList[self.m_curIndex]
        settingConfig.dragonUuid = tostring(dragonId)
        settingConfig.garrisonDragonUuid = tostring(garrisonDragonUuid)
    end

    local cmd = Drequire("game.QuickEquipment_v2020.QuickEquipSetDataCmd_v2020").create(self.m_curIndex, dict, callback)
    cmd:send()
end

function QuickEquipmentController_v2020:saveFormationData(formation)
    local newTbl = { formation_cli = { formationPage = formation } }
    local dict = luaToDictAutoConvert(newTbl)
    
    local function callback()
        local settingConfig = self.settingList[self.m_curIndex]
        settingConfig.formationPage = formation
        settingConfig.tacticsUid = nil 
    end

    local cmd = Drequire("game.QuickEquipment_v2020.QuickEquipSetDataCmd_v2020").create(self.m_curIndex, dict, callback)
    cmd:send()
end


function QuickEquipmentController_v2020:saveTacticsData(tactics)
    local newTbl = { tactics_cli = { tacticsUid = tactics } }
    local dict = luaToDictAutoConvert(newTbl)
    
    local function callback()
        local settingConfig = self.settingList[self.m_curIndex]
        settingConfig.tacticsUid = tactics
        settingConfig.formationPage = "0"
    end

    local cmd = Drequire("game.QuickEquipment_v2020.QuickEquipSetDataCmd_v2020").create(self.m_curIndex, dict, callback)
    cmd:send()
end

function QuickEquipmentController_v2020:saveMagicData(formation)
    local newTbl = { magic_cli = { skills = {} } }

    for key, value in pairs(self.m_magicWearInfo) do
        if value.magicId and value.magicId ~= "" then
            table.insert(newTbl.magic_cli.skills, {
                position = key,
                skillId = value.magicId,
            })
        end
    end

    local function callback()
        local settingConfig = self.settingList[self.m_curIndex]
        settingConfig.magicSkills = {}
        for key, value in pairs(self.m_magicWearInfo) do
            settingConfig.magicSkills[key] = value.magicId
        end
    end
    
    local dict = luaToDictAutoConvert(newTbl)
    
    local cmd = Drequire("game.QuickEquipment_v2020.QuickEquipSetDataCmd_v2020").create(self.m_curIndex, dict, callback)
    cmd:send()
end

-- 保存奇迹光耀
function QuickEquipmentController_v2020:saveWunderData(wunder)
    local newTbl = { miracle_buff_cli = { miracleLevel = wunder } }

    local dict = luaToDictAutoConvert(newTbl)
    
    local function callback()
        local settingConfig = self.settingList[self.m_curIndex]
        settingConfig.wunder = wunder
    end

    local cmd = Drequire("game.QuickEquipment_v2020.QuickEquipSetDataCmd_v2020").create(self.m_curIndex, dict, callback)
    cmd:send()
end

-- 【awen】请求修改组名
function QuickEquipmentController_v2020:reqRenameGroup(index, name)
    local cmd = Drequire("game.QuickEquipment_v2020.QuickEquipRenameCmd_v2020").create(index, name)
    cmd:send()
end

-- 【awen】处理修改组名
function QuickEquipmentController_v2020:ackRenameGroup(index, name)
    self.v_groupData[index].title = name
    CCSafeNotificationCenter:postNotification("QucikEquipmentCell:refresh", CCInteger:create(index))
end

function QuickEquipmentController_v2020:getEquipLackTbl()
    --领主数量 SettingListPlayerId
    --英雄数量
    --龙晶
    if self.m_equipLackTbl then
        return self.m_equipLackTbl
    end

    local settingList = QuickEquipmentController_v2020.getInstance():getSettingList()

    for index, settingConfig in pairs(settingList) do
        local generalEquipNum = 0
        local crystalNum = 0
        local dragonNum = 0
        local herpEquipTbl = {}
        local heroEquipNum = 0
        local talentNum = 0
        local formationNum = 0
        local tacticsNum = 0
        local magicNum = 0
        local wunderNum = 0
        local crownNum = 0

        local lordEquips = self:getLordEquip(index)
        if lordEquips then
            if lordEquips.equips then
                generalEquipNum = #lordEquips.equips
            end
        end

        if settingConfig.knightTitle and "" ~= settingConfig.knightTitle and "0" ~= settingConfig.knightTitle then
            crystalNum = 1
        end

        if settingConfig.dragonUuid and settingConfig.dragonUuid ~= "" then
            dragonNum = 1
        end

        if settingConfig.lordTalent and atoi(settingConfig.lordTalent) > 0 then
            talentNum = 1
        end
        
        if settingConfig.formationPage and atoi(settingConfig.formationPage) > 0 then
            formationNum = 1
        end
        
          
        if settingConfig.tacticsUid and settingConfig.tacticsUid ~= "" then
            tacticsNum = 1
        end

        if settingConfig.magicSkills then
            local tempCount = 0
            for _, value in pairs(settingConfig.magicSkills) do
                if value and value ~= "" and value ~= "-1" then
                    tempCount = tempCount + 1
                end
            end
            magicNum = tempCount
        end

        if settingConfig.wunder and settingConfig.wunder > 0 then
            wunderNum = 1
        end

        if settingConfig.crownId and settingConfig.crownId ~= "" and settingConfig.crownId ~= "-1" then
            crownNum = 1
        end

        local heroEquips = self:getHeroEquip(index)
        for k, v in pairs(heroEquips) do
            heroEquipNum = heroEquipNum + 6
            if v.equips then
                local equipCount = #v.equips
                heroEquipNum = heroEquipNum - equipCount
                herpEquipTbl[k] = 6 - equipCount
            else
                herpEquipTbl[k] = 6
            end
        end

        local tempTbl = {}
        tempTbl["generalLackEquipNum"] = 7 - generalEquipNum
        tempTbl["heroLackEquipNum"] = heroEquipNum
        tempTbl["crystalLackNum"] = 1 - crystalNum
        tempTbl["dragonLackNum"] = 1 - dragonNum
        tempTbl["talentLackNum"] = 1 - talentNum
        if not isFunOpenByKey('formation_train_close_1') then
            tempTbl["formationLackNum"] = 1 - formationNum
        end
        tempTbl["magicLackNum"] = 2 - magicNum
        tempTbl["wunderLackNum"] = 1 - wunderNum
        tempTbl["crownLackNum"] = 1 - crownNum
        tempTbl["heroDetail"] = herpEquipTbl
        tempTbl["tactics"] = tacticsNum --是否装备了阵法
        
        if not self.m_equipLackTbl then
            self.m_equipLackTbl = {}
        end
        self.m_equipLackTbl[index] = tempTbl
    end

    return self.m_equipLackTbl or {}
end

-- 计算激活需要的龙韵石数量 和 可分解龙韵石的数量
function QuickEquipmentController_v2020:calculateBedgeNum(bedgeIdVec)
    local size = #bedgeIdVec
    local needNum = 0
    local haveNum = 0

    for i = 1, size do
        local info = ToolController:call("getToolInfoByIdForLua", bedgeIdVec[i])
        local cnt = 1
        local level = (tonumber(info:getProperty("para5")) or 0) - 1 -- 等级文本

        if level > 0 then
            needNum = needNum + math.pow(2,level) * cnt  -- 换算成1级龙韵石的数量
        else
            needNum = needNum + cnt
        end
    end

    local resLists = ToolController:call("getInstance"):getProperty("m_typeTools")
    local tmpVec = resLists[19]

    for i,v in ipairs(tmpVec) do
        local info = ToolController:call("getToolInfoByIdForLua", v)
        local cnt = info:call("getCNT")
        local level = (tonumber(info:getProperty("para5")) or 0) - 1 -- 等级文本

        if level > 0 then
            haveNum = haveNum + math.pow(2,level) * cnt  -- 换算成1级龙韵石的数量
        else
            haveNum = haveNum + cnt
        end
    end

    return needNum, haveNum
end 

function QuickEquipmentController_v2020:getUserOneKeyChangeSetting()
    return UserSettingController.getUserSettingByKey("new_onekey_change")
end

function QuickEquipmentController_v2020:isUsingQuickEquipV2020()
    if GlobalDataCtr.checkIsGreenServer() 
    or GlobalData:call("shared"):getProperty("serverType") == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
        return CCCommonUtilsForLua:isFunOpenByKey("one_key_load")
    else
        return CCCommonUtilsForLua:isFunOpenByKey("one_key_load") and UserSettingController.getUserSettingByKey("new_onekey_change")
    end
end

return QuickEquipmentController_v2020

