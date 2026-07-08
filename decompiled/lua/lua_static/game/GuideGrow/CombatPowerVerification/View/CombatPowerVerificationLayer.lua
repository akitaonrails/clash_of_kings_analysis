---------------------------------------------------------------------------------------------
-- 模块 : COK - 我要变强 
-- 描述 : 战力验证 视图类layer
---------------------------------------------------------------------------------------------
local MailManager = require("game.Mail.MailManager").getInstance()
local CombatPowerVerificationLayer = class("CombatPowerVerificationLayer", cc.Layer)
local OFFSET_X = 0
local OFFSET_Y = -150
local DEFAULT_OFFSET_X = 0
local DragonState = {
    Dragon_UnActive = 0, -- 未激活
    Dragon_Hatching = 1, -- 孵化中
    Dragon_Hatched  = 2,  -- 孵化完成
    Dragon_Normal   = 3,   -- 正常状态
}
local HERO_TAB_TYPE = {
    HERO_TAB_ALL     = 0, -- 全部
    HERO_TAB_COMBAT  = 1, -- 战斗
    HERO_TAB_DEV     = 2, -- 发展
    HERO_TAB_SUPPORT = 3, -- 辅助
}
------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:ctor(params)
    local viewSize = params.viewSize
    CCLoadSprite:call("loadDynamicResourceByName", "PVE2023_face")
    CCLoadSprite:call("loadDynamicResourceByName", "CombatPowerVerification_face")
    utils.getExtendClass( "Template_ui" ):create(self,"CombatPowerVerificationLayer.ccbi",0,viewSize,true,{
        'onBtnSoldier', 'onClickHeroBtn', 'onClickDragonBtn','onClickDelDragon',
        'onClickDelHero', 'onClickAormation','onClickDelBook', 'onClickModel', 'onShowMails'
    })
	self:initView()
    self:refreshView()
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图 
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:initView()
    self.mgrIns = CombatPowerVerificationMgr.getInstance()
    self.command = self.mgrIns:getCommand()
    self.query = self.mgrIns:getQuery()
    LuaScriptGuideController:getInstance():addUI("CPVMain_INF_1", self.ui.m_monsterBase)
    gNotifierCenter:listen(Events.OnCPVMarchBegin, self.refreshMarch, self)
    gNotifierCenter:listen(Events.OnCPVSelectMonsterConfirm, self.refreshView, self)
    gNotifierCenter:listen(Events.OnCPVBattleViewSave, self.initFromLastFormation, self)
    self.ui.m_btnModel:setVisible(self.query:isDebug())
    self.m_lostPower = {} 
    self.m_lastKill = {}
    self.m_lastDeath = {}
    self.m_lastHurt = {}
    self.m_lastLive = {}
    self:initStaticTxt()
    self:initCastleNode()
    self:refreshMailInfo()
end
---------------------------------------------------------------------------------------------
-- initStaticTxt -- 初始化静态文本
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_dragonTxt, getLang('169040')},
        {self.ui.m_heroTxt, getLang('169041')},
        {self.ui.txt_aormationName, getLang('52512479')},
        {self.ui.m_armySetTxt, getLang('108557')},
        {self.ui.m_killTxt1, getLang('105543')},
        {self.ui.m_killTxt2, getLang('105543')},
        {self.ui.m_deathTxt1, getLang('105544')},
        {self.ui.m_deathTxt2, getLang('105544')},
        {self.ui.m_hurtTxt1, getLang('105545')},
        {self.ui.m_hurtTxt2, getLang('105545')},
        {self.ui.m_aliveTxt1, getLang('105546')},
        {self.ui.m_aliveTxt2, getLang('105546')},
        {self.ui.m_labelPower1, getLang('45000233', "0")},
        {self.ui.m_labelPower2, getLang('45000233', "0")},
        {self.ui.m_labelKill1, "0"},
        {self.ui.m_labelKill2, "0"},
        {self.ui.m_labelDead1, "0"},
        {self.ui.m_labelDead2, "0"},
        {self.ui.m_labelHurt1, "0"},
        {self.ui.m_labelHurt2, "0"},
        {self.ui.m_labelLive1, "0"},
        {self.ui.m_labelLive2, "0"},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

    local buttonTextArr = {
        {self.ui.m_btnModel, getLang('5600231')},
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end
end
---------------------------------------------------------------------------------------------
-- initCastleNode -- 初始化城堡节点
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:initCastleNode()
    -- local castleNode = Drequire('utils.CastleBuilder'):create()
    -- if castleNode then
    --     castleNode:setScale(0.8)
    --     self.ui.m_playerPos:addChild(castleNode)
    -- end
    local defCastle = 'face_defCastle_out'
    local avatarShow = Drequire("game.avatar.AvatarFaceShowView"):create(defCastle)
    avatarShow:setScale(0.8)
    avatarShow:setPosition(ccp(OFFSET_X + DEFAULT_OFFSET_X, OFFSET_Y))
    self.ui.m_playerPos:addChild(avatarShow)
end
---------------------------------------------------------------------------------------------
-- onEnter -- 进入视图 
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    registerScriptObserver(self, self.setHero, MessageType.MSG_BATTLEHERO_SELECTED_HERO)
    registerScriptObserver(self, self.setDragon, MessageType.MSG_BATTLEHERO_SELECTED_DRAGON)
    registerScriptObserver(self, self.setAormationInfo, MessageType.MSG_BATTLEVIEW_AORMATION)
    registerScriptObserver(self, self.setBattleBook, "msg_battleview_bookUuid")
    registerScriptObserver(self, self.refreshMailInfo, "mailListAdd")
    self:initFromLastFormation()
    -- LuaScriptGuideController:getInstance():push('54073129')
end
---------------------------------------------------------------------------------------------
-- onExit -- 离开视图  
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:onExit()
    unregisterScriptObserver(self, MessageType.MSG_BATTLEHERO_SELECTED_HERO)
    unregisterScriptObserver(self, MessageType.MSG_BATTLEHERO_SELECTED_DRAGON)
    unregisterScriptObserver(self, MessageType.MSG_BATTLEVIEW_AORMATION)
    unregisterScriptObserver(self, "msg_battleview_bookUuid")
    unregisterScriptObserver(self, "mailListChange")
end
---------------------------------------------------------------------------------------------
-- onCleanup -- 清理视图 
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:onCleanup()
    gNotifierCenter:ignoreScope(self)
end
---------------------------------------------------------------------------------------------
-- refreshView -- 刷新视图
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:refreshView()
    local monsterData, diff_level, index_type = self.query:getCurSelectMonster()
    if diff_level and index_type then
        self.command:setMonsterCurLevel(diff_level)
        self.command:setMonsterCurType(index_type)
    end
    local config_id = monsterData.model
    self.ui.m_monsterPos:removeAllChildren()
    local monster_node = Drequire('game.GuideGrow.CombatPowerVerification.View.CPVMonsterNode'):create(config_id, true)
    self.ui.m_monsterPos:addChild(monster_node)
    self.m_monsterNode = monster_node
    self.m_targetId = monsterData.id
end
---------------------------------------------------------------------------------------------
-- refreshMailInfo -- 刷新邮件内容
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:refreshMailInfo()
    local mailInfo = self.query:getLastestMail()
    if not mailInfo then
        MailController:call("updateMailByChannelListType", 34)
        return
    end
    local winner = mailInfo:getProperty("winner")
    self.ui.m_winSpr:setVisible(winner == PlayerInfoController:getUid())
    local _attUser = dictToLuaTable(mailInfo:getProperty("attUser"))
    local _defUser = dictToLuaTable(mailInfo:getProperty("defUser"))
    local mailUser = {_attUser, _defUser}
    local mailPower = {mailInfo:getProperty("atkPowerLost"), mailInfo:getProperty("defPowerLost")}
    local mailReport = {mailInfo:getProperty("attReport"), mailInfo:getProperty("defReport")}
    local mailArmyTotal = {mailInfo:getProperty("atkArmyTotal"), mailInfo:getProperty("defArmyTotal")}
    local mailAlliance = {mailInfo:getProperty("atkAlliance"), mailInfo:getProperty("defAlliance")}
    local mailGenKill = {mailInfo:getProperty("atkGenKill"), mailInfo:getProperty("defGenKill")}
    local mailTowerKill = {nil, mailInfo:getProperty("defTowerKill")}
    local mailFortLost = {nil, mailInfo:getProperty("defFortLost")}
    for i = 1, 2 do
        -- 战斗力
        local lostPower = mailPower[i]
        local lastLostPower = self.m_lostPower[i]
        if lostPower == 0 then
            self.ui["m_labelPower"..i]:setString(getLang('45000233', getLang("105508")))	-- 105508=无损失
        else
            self.ui["m_labelPower"..i]:setString(getLang('45000233', "-" .. CC_CMDITOA(lostPower)))
        end
        if lastLostPower then
            self:setCompareInfo(lostPower, lastLostPower, self.ui["m_powerCompare" .. i])
        end
        self.m_lostPower[i] = lostPower

        -- 士兵人数
        local kill = 0
        local dead = 0
        local hurt = 0
        local heal = 0
        local live = 0
        local fort = 0

        if mailReport[i] then
            for _,v in ipairs(arrayToLuaTable(mailReport[i]) or {}) do
                dead = dead + (tonumber(v.dead) or 0)
                hurt = hurt + (tonumber(v.hurt) or 0)
                kill = kill + (tonumber(v.kill) or 0)
                heal = heal + (tonumber(v.heal) or 0)
                live = live + (tonumber(v.num) or 0)
            end
        end

        if mailArmyTotal[i] then
            local _d = dictToLuaTable(mailArmyTotal[i])
            dead = tonumber(_d.dead) or 0
            hurt = tonumber(_d.hurt) or 0
            kill = tonumber(_d.kill) or 0
            live = tonumber(_d.num) or 0
        end

        if mailGenKill[i] then
            for _,v in ipairs(arrayToLuaTable(mailGenKill[i]) or {}) do
                kill = kill + (tonumber(v) or 0)
            end
        end

        if mailTowerKill[i] then
            for _,v in ipairs(arrayToLuaTable(mailTowerKill[i]) or {}) do
                kill = kill + (tonumber(v.kill) or 0)
            end
        end

        if mailFortLost[i] then
            for _,v in ipairs(arrayToLuaTable(mailFortLost[i]) or {}) do
                kill = kill + (tonumber(v.kill) or 0)
                fort = fort + (tonumber(v.dead) or 0)
            end
        end

        self.ui["m_labelKill"..i]:setString(CC_CMDITOA(kill))		--消灭
        self.ui["m_labelDead"..i]:setString(CC_CMDITOA(dead))		--损失
        self.ui["m_labelHurt"..i]:setString(CC_CMDITOA(hurt))		--受伤
        self.ui["m_labelLive"..i]:setString(CC_CMDITOA(live))		--存活

        local lastKill = self.m_lastKill[i]
        local lastDeath = self.m_lastDeath[i]
        local lastHurt = self.m_lastHurt[i]
        local lastLive = self.m_lastLive[i]
        if lastKill and lastDeath and lastHurt and lastLive then
            self:setCompareInfo(kill, lastKill, self.ui["m_killCompare" .. i])
            self:setCompareInfo(dead, lastDeath, self.ui["m_deathCompare" .. i])
            self:setCompareInfo(hurt, lastHurt, self.ui["m_hurtCompare" .. i])
            self:setCompareInfo(live, lastLive, self.ui["m_aliveCompare" .. i])
        end
        self.m_lastKill[i] = kill
        self.m_lastDeath[i] = dead
        self.m_lastHurt[i] = hurt
        self.m_lastLive[i] = live

		local _name, _head = MailManager:getHeadAndName(mailUser[i], 60, mailInfo)
		if _name then
			self.ui["m_labelName"..i]:setString(_name)
		end
    end
end
---------------------------------------------------------------------------------------------
-- setCompareInfo -- 设置对比数据
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:setCompareInfo(newNum, oldNum, base_node)
    oldNum = atoi(oldNum)
    base_node:removeAllChildren()
    if newNum > oldNum then
        local picName = "EquipPVE_icon_01.png"
        local spr = utils.getSafeSprite(picName, picName)
        spr:setScale(0.8)
        base_node:addChild(spr)
    elseif oldNum > newNum then
        local picName = "EquipPVE_icon_02.png"
        local spr = utils.getSafeSprite(picName, picName)
        spr:setScale(0.8)
        base_node:addChild(spr)
    end
end
---------------------------------------------------------------------------------------------
-- refreshMarch -- 刷新行军
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:refreshMarch()
    local src = ccp(0, 0)
    local monst_pos_x,monst_pos_y = self.ui.m_monsterFoot:getPosition()
    local dst = ccp(monst_pos_x, monst_pos_y - 20)
    -- local dst = ccp(self.ui.m_monsterFoot:getPosition())
    dst = self.ui.m_monsterFoot:getParent():convertToWorldSpace(dst)
    dst = self.ui.m_subNode:convertToNodeSpace(dst)
    self.m_marchAnima = utils.getMarchArmyNodeClass():create({
		startPos = src,
		endPos = dst,
		startDelay = 0.5,
		endDelay = 4,
        armyScale = 0.35,
		cb = function (  )
            self.command:marchForPowerVerify(self.m_targetId)
		end
	})
	self.ui.m_subNode:addChild(self.m_marchAnima)
    self.m_marchAnima:showAttackAnima()
end
---------------------------------------------------------------------------------------------
-- initFromLastFormation -- 初始化龙、英雄、书
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:initFromLastFormation()
    local key = self.query:getSaveLocalKey()
    local lastFormatStr = CCUserDefault:sharedUserDefault():getStringForKey(key, "")
    if string.isNilOrEmpty(lastFormatStr) then
        self:getHeroData()
        self:getDragonData()
        self:updSetAormationInfo()
    else
        local lastFormatJson = utils.jsonDecode(lastFormatStr)
        local flag = lastFormatJson.formatStr ~= ""
        if flag then
            if (CCCommonUtilsForLua:isFunOpenByKey("general_battle") and lastFormatJson.formatHeroId ~= "") then
                local heroId = lastFormatJson.formatHeroId
                local heroInfo = HeroManager.getHeroInfoById(heroId)
                if heroInfo then
                    self:setHero(CCString:create(heroId))
                end
            end

            if (CCCommonUtilsForLua:isFunOpenByKey("dragon_battle") 
            and lastFormatJson.formatDragonUUid ~= "") then
                local dragonUuid = lastFormatJson.formatDragonUUid
                local dragonInfo = DragonController:call("getDragonInfoByUuid", dragonUuid)
                if dragonInfo ~= nil then
                    if (CCCommonUtilsForLua:isFunOpenByKey("dragon_friend_polish")) then

                        if (dragonInfo:call("getUseFlag") == 1) then
                            CCCommonUtilsForLua:call("flyHint", "", "", _lang("139341"))
                            return
                        end
                    end                    
                    if dragonInfo:call("getInMarch") == false 
                    and dragonInfo:call("getObtain") 
                    and dragonInfo:call("getState") == DragonState.Dragon_Normal then
                        local dragonIndex = DragonController:call("getDragonIndexByUuid", dragonUuid)
                        self:setDragon(CCInteger:create(dragonIndex))
                    else
                        CCCommonUtilsForLua:call("flyHint", "", "", _lang("164970"))
                    end
                end
            end
            
            if lastFormatJson.formatAormation ~= "" then
                local aormationId = lastFormatJson.formatAormation
                local dict = CCDictionary:create()
                dict:setObject(CCString:create(aormationId), "aormationId")
                if isFunOpenByKey('formation_train') then
                    FormationTrainCtr.getInstance():checkAormationState(dict)
                else
                    TacticalDepController.getInstance():checkAormationState(dict)
                end
            end
            
            if BattleBookCtl.getInstance():isWearZhenFaOpen() then
                if lastFormatJson.battleBookUuid and lastFormatJson.battleBookUuid ~= "" then
                    local dict = CCDictionary:create()
                    dict:setObject(CCString:create(lastFormatJson.battleBookUuid), "battleBookUuid")
                    BattleBookCtl.getInstance():checkBattleBookState(dict)
                end
            end
        end
    end
end
---------------------------------------------------------------------------------------------
-- onBtnSoldier -- 点击配兵
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:onBtnSoldier(pSender, event)
	if utils.delayClickBtn(pSender,1) then
		return
	end
    local view = Drequire("game.CommonPopup.BattleView"):createViewForCombatPower(self.query:getArmyScope())
    PopupViewController:call("addPopupInView", view)
end
---------------------------------------------------------------------------------------------
-- 删除英雄
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:onClickDelHero(pSender, event)
    if (not CCCommonUtilsForLua:isFunOpenByKey("general_battle")) then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("169042"))
        return
    end
    if (FunBuildController:call("getMainCityLv") < GlobalData:call("shared"):getProperty("heroMarchMainCityLvLimit")) then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang_1("169685", CC_ITOA(GlobalData:call("shared"):getProperty("heroMarchMainCityLvLimit"))))
        return
    end
    self:setHero(CCString:create(""))
end
---------------------------------------------------------------------------------------------
-- setHero -- 设置英雄
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:setHero(ref)
    if (ref == nil) then
        return
    end
    self.m_heroId = ref:getCString()
    local heroInfo = HeroManager.getHeroInfoById(self.m_heroId)
    if heroInfo and self.m_heroId ~= "" then
        self.ui.m_delHeroBtn:setVisible(true)
        local picName = heroInfo.pic
        if (CCCommonUtilsForLua:isFunOpenByKey("hero_avatar_chuzheng")) then
            local dict = CCDictionary:create()
            dict:setObject(CCString:create(self.m_heroId), "heroId")
            require("game.hero.HeroSkinManager").getInstance():fireCommonEvent("isHeroEquipSkin", dict)
            local status = 0
            if (dict:objectForKey("isEquip")) then
                status = dict:valueForKey("isEquip"):intValue()
            end
            if(status == 1 and dict:objectForKey("skinId")) then
                picName = picName..dict:valueForKey("skinId"):getCString()
            end
        end
        picName = picName..".png"
        if (CCLoadSprite:call("getSF", picName) == nil) then
            picName = "hero_head_1.png"
        end
        local pFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName)
        self.ui.m_heroSpr:setSpriteFrame(pFrame)
        self.ui.m_heroSpr:setScale(0.85)
        local title = CCCommonUtilsForLua:getPropById(self.m_heroId, "title")
        title = _lang(title)
        self.ui.m_heroTxt:setString(title)
        self.ui.m_heroYesSpr:setVisible(true)
        self.ui.m_heroSprCover:setVisible(false)
    else
        self.ui.m_delHeroBtn:setVisible(false)
        local sprName = "icon_battle_head_hero.png"
        self.ui.m_heroSprCover:setVisible(true)
        local pFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprName)
        self.ui.m_heroSpr:setSpriteFrame(pFrame)
        self.ui.m_heroTxt:setString(_lang("169041"))
        self.ui.m_heroYesSpr:setVisible(false)   
    end
    self.command:saveHeroInfo(self.m_heroId)
end
---------------------------------------------------------------------------------------------
-- onClickHeroBtn -- 点击选英雄
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:onClickHeroBtn(pSender, event)
    local general_battle = CCCommonUtilsForLua:isFunOpenByKey("general_battle")
    if not general_battle then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("169042"))
        return
    end

    if (FunBuildController:call("getMainCityLv") < GlobalData:call("shared"):getProperty("heroMarchMainCityLvLimit")) then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang_1("169685", CC_ITOA(GlobalData:call("shared"):getProperty("heroMarchMainCityLvLimit"))))
        return
    end

    local arr = arrayToLuaTable(getCanMarchHeroId())
    local type = SOILDERTYPE.HERO; -- C++ SOILDERTYPE.HERO
    local count = 0
    local idVec = {}
    for index, value in ipairs(arr) do
        if value ~= nil then
            table.insert(idVec, value)
            local heroInfo = HeroManager.getHeroInfoById(value);
            if heroInfo ~= nil then
                local battle = tonumber(heroInfo["battle"])
                if battle == 1 then
                    count = count + 1
                end
            end
        end
    end
    if #idVec == 1 then
        if (count == 0) then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang("169683"))
            return
        end
        if (self.m_heroId == "" or (self.m_battlType == PveTrainingType.PveHeroTraining and CCCommonUtilsForLua:isFunOpenByKey("test_hero_switch"))) then
            self:setHero(CCString:create(idVec[1]))
        else
            self:setHero(CCString:create(""))
        end
        return
    end
    if (#idVec <= 0) then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("169684"))
        return
    end
    local selectIndex = -1
    for index, value in ipairs(idVec) do
        if self.m_heroId == value then
            selectIndex = index
            break
        end
    end
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("OpenBattleHeroSelectView"), "name")
    dict:setObject(CCString:create(type), "type")
    dict:setObject(CCString:create(selectIndex), "selectIndex")
    dict:setObject(CCString:create(HERO_TAB_TYPE.HERO_TAB_COMBAT), "heroTabType")
    dict:setObject(CCString:create("false"), "isFormation")
    dict:setObject(CCString:create(self.m_heroId), "heroId")
    LuaController:call("openPopViewInLua", dict)
end
---------------------------------------------------------------------------------------------
-- getHeroData -- 获取默认英雄
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:getHeroData()
    -- 当前分类里等级最高的英雄id
    local maxLvHeroId = ""
    -- 最高等级
    local maxLv = 0
    -- 最高等级英雄的系别
    local maxLvSubtype = -1
    local dataVec ={}
    local arr = {}
    if (self.m_battlType == PveTrainingType.PveHeroTraining and CCCommonUtilsForLua:isFunOpenByKey("test_hero_switch")) then
        local PveDataController = require("game.Training.PveDataController")
        arr = PveDataController:getInstance():getPveMarchHeroIds()
    else
        arr = arrayToLuaTable(getCanMarchHeroId())
    end
    local count = 0
    for key, value in pairs(arr) do
        if value ~= nil then
            local heroId = value
            local heroInfo = HeroManager.getHeroInfoById(heroId)
            if (heroInfo ~= nil and heroInfo["battle"] ~= nil) then
                local battle = tonumber(heroInfo["battle"])
                if (battle == 1) then
                    count = count + 1
                    if heroInfo["subtype"] ~= nil then
                        local subtype = tonumber(heroInfo["subtype"])
                        -- 如果是通用分类或者是自己分类
                        if (subtype == HERO_TAB_TYPE.HERO_TAB_ALL 
                        or subtype == self.m_heroTabType)
                        and heroInfo["level"] ~= nil then
                            local level = tonumber(heroInfo["level"])
                            if level ~= nil then
                                -- 选择等级高的，或者同等级通用英雄（因为通用英雄在英雄列表里靠前）
                                if(maxLv < level or 
                                (maxLv == level 
                                and subtype == HERO_TAB_TYPE.HERO_TAB_ALL 
                                and maxLvSubtype ~= HERO_TAB_TYPE.HERO_TAB_ALL)) then
                                    maxLv = level
                                    maxLvSubtype = subtype
                                    maxLvHeroId = heroId
                                end
                            end
                        end
                    end
                end       
            end
        end
    end
    local arr_len = #arr
    if (arr_len > 0) and not (arr_len == 1 and count == 0) then
        self.ui.m_heroSprCover:setVisible(true)
        if ((self.m_battlType == PveTrainingType.PveHeroTraining 
        and CCCommonUtilsForLua:isFunOpenByKey("test_hero_switch") 
        or CCCommonUtilsForLua:isFunOpenByKey("march_with_hero"))) then
            -- 如果找到分类里最高等级的英雄id
            if(maxLvHeroId ~= "" 
            and not (self.m_battlType == PveTrainingType.PveHeroTraining 
            and CCCommonUtilsForLua:isFunOpenByKey("test_hero_switch"))) then
                self:setHero(CCString:create(maxLvHeroId))
            end
        end
    end
end
---------------------------------------------------------------------------------------------
-- getDragonData -- 获取默认龙
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:getDragonData()   
    local dragons_vec = DragonController:call("getDragonVector")
    local count = 0
    for index, value in ipairs(dragons_vec) do
        if (value:call("getInMarch") == false 
        and value:call("getObtain") 
        and value:call("getState") == DragonState.Dragon_Normal 
        and value:call("getUseFlag") == 0 
        and value:call("getIntimacy") > 0) then
            count = count + 1
        end
    end
    if (count > 0) then
        if (self:checkPlayerDragonCount() and count == 1 and not self:checkPlayerDragonLevel()) then
            self.ui.m_dragonSprCover:setVisible(true)
            self.ui.m_dragonBgLeft:setColor(cc.GRAY)
            self.ui.m_dragonBgRight:setColor(cc.GRAY)
        else
            self.ui.m_dragonSprCover:setVisible(false)
            local index = 1
            local maxLevel = 0
            for idx, value in ipairs(dragons_vec) do
                if (value:call("getUseFlag") == 0 
                and value:call("getInMarch") == false 
                and value:call("getObtain") 
                and value:call("getState") == DragonState.Dragon_Normal 
                and value:call("getIntimacy") > 0) then
                    local tlevel = value:call("getLevel")
                    if (tlevel > maxLevel) then
                        maxLevel = tlevel
                        index = idx
                    end
                end
            end
            self:setDragon(CCInteger:create(index-1)) 
        end
    end
end
---------------------------------------------------------------------------------------------
-- setDragon -- 设置龙
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:setDragon(ref)
    if (ref == nil) then
        return
    end
    self.m_dragonIndex = ref:getValue()
    local dragonInfo = DragonController:call("getInstance"):call("getDragonInfoByIndex", self.m_dragonIndex)
    if dragonInfo ~= nil then
        local picName = dragonInfo:call("getHeadPic")
        local pFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName)
        self.ui.m_dragonSpr:setSpriteFrame(pFrame)
        self.ui.m_dragonTxt:setString(_lang(dragonInfo:call("getName")))
        self.ui.m_dragonYesSpr:setVisible(true)
        self.m_dragonPower = dragonInfo:call("getPower")
        self.ui.m_delDragonBtn:setVisible(true)
        self.ui.m_dragonSprCover:setVisible(false)
    else
        local speName = "icon_battle_head_dragon.png"
        self.ui.m_dragonSprCover:setVisible(true)
        local pFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(speName)
        self.ui.m_dragonSpr:setSpriteFrame(pFrame)
        self.ui.m_dragonTxt:setString(_lang("169040"))
        self.ui.m_dragonYesSpr:setVisible(false)
        self.m_dragonPower = 0
        self.ui.m_delDragonBtn:setVisible(false)
    end
    self.command:saveGragonInfo(self.m_dragonIndex)
end
---------------------------------------------------------------------------------------------
-- onClickDragonBtn -- 点击选龙
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:onClickDragonBtn(pSender, event)   
    if (not CCCommonUtilsForLua:isFunOpenByKey("dragon_battle")) then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("169042"))  -- 开关没开
        return
    end

    local dragons = DragonController:call("getDragonVector")
    local indexVec = {}
    for index, value in ipairs(dragons) do
        if (value:call("getInMarch") == false and value:call("getObtain") and value:call("getState") == DragonState.Dragon_Normal) then
            table.insert(indexVec, index)
        end
    end

    if (self:checkPlayerDragonCount() and #indexVec == 1) then
        local dragonConfig = DragonController:call("getInstance"):call("getDragonDataConfig")
        if (not self:checkPlayerDragonLevel() and #dragonConfig > 5) then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang_1("169043", dragonConfig[6]))  -- DragonController::getInstance()->dragonConfig[5]
            return
        end        
        if (self.m_dragonIndex == -1) then
            self:setDragon(CCInteger:create(indexVec[1]-1))
        else
            self:setDragon(CCInteger:create(-1))
        end
        return
    end

    local selectIndex = -1
    for index, value in ipairs(indexVec) do 
        if (self.m_dragonIndex == value-1) then
            selectIndex = value-1
            break
        end
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("OpenBattleHeroSelectView"), "name")
    dict:setObject(CCString:create(SOILDERTYPE.DRAGON), "type")
    dict:setObject(CCString:create(selectIndex), "selectIndex")
    dict:setObject(CCString:create(HERO_TAB_TYPE.HERO_TAB_COMBAT), "heroTabType")
    dict:setObject(CCString:create("false"), "isFormation")
    dict:setObject(CCString:create(""), "heroId")
    LuaController:call("openPopViewInLua", dict)
end
---------------------------------------------------------------------------------------------
-- onClickDelDragon -- 点击删除龙
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:onClickDelDragon(pSender, event)
    self:setDragon(CCInteger:create(-1))
end
---------------------------------------------------------------------------------------------
-- checkPlayerDragonCount -- 获取龙数量
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:checkPlayerDragonCount()
    local ret = false
    local dragons = DragonController:call("getDragonVector")
    local count = 0
    for index, value in ipairs(dragons) do
        if (value:call("getState") == DragonState.Dragon_Normal) then
            if count ~= 0 then  -- 没有必要遍历完
                return false
            end
            count = count + 1
        end
    end

    if (count == 1) then
        ret = true
    end
    
    return ret
end
---------------------------------------------------------------------------------------------
-- checkPlayerDragonLevel -- 获取龙等级
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:checkPlayerDragonLevel()
    local ret = false
    local dragons = DragonController:call("getDragonVector")

    if (#dragons == 0) then
        return false
    end

    local dragonConfig = DragonController:call("getInstance"):call("getDragonDataConfig")
    if #dragonConfig <= 5 then
        return false
    end

    if (dragons[1]:call("getLevel") < tonumber(dragonConfig[6])) then
        return false
    end

    return true
end
---------------------------------------------------------------------------------------------
-- 阵法选择
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:onClickAormation(pSender, event)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(self.m_aormationId), "aormationId")
    if isFunOpenByKey('formation_train') then
        if BattleBookCtl.getInstance():isWearZhenFaOpen() then
            --战技书替换阵法佩戴
            BattleBookCtl.getInstance():showBattleBookSelectView(self.battleBookUuid,dict)
            return
        end
        local view = Drequire("game.formationTrain.common.FTBattleView"):create(dict)
        PopupViewController:addPopupView(view)
    else
        local view = Drequire("game.TacticalDeploy.TacticalDepBattleView"):create(dict)
    	PopupViewController:addPopupView(view)
    end
end
---------------------------------------------------------------------------------------------
-- 更新书
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:updSetAormationInfo()
    local dict = CCDictionary:create()
    if isFunOpenByKey('formation_train') then
        FormationTrainCtr.getInstance():setBattleSel(dict)
        self:setAormationInfo(dict:objectForKey("aormationId"))
    elseif CCCommonUtilsForLua:isFunOpenByKey("aormation") then
        TacticalDepController.getInstance():setBattleSel(dict)
        if dict:objectForKey("aormationId") then
            local aormationId = dict:valueForKey("aormationId"):getCString()
            if aormationId ~= "" then
                self:setAormationInfo(dict:objectForKey("aormationId"));
            else
                self:setAormationInfo(CCString:create(""))
            end
        end
    else
        self.ui.m_bookNode:setVisible(false)
    end
end
---------------------------------------------------------------------------------------------
-- 阵法设置
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:setAormationInfo(ref)
    if not ref then
        return
    end
    self.battleBookUuid = ""
    self.m_aormationId = ref:getCString()
    self.ui.m_aormationSpr:setScale(1)
    if (self.m_aormationId == "") then
        self.ui.txt_aormationName:setString(getLang('52512479'))
        self.ui.m_aormationSpr:setVisible(false)
        self.ui.m_aorSprCover:setVisible(true)
        self.ui.m_delBookBtn:setVisible(false)
    else
        self.ui.m_delBookBtn:setVisible(true)
        self.ui.m_aorSprCover:setVisible(false)
        self.ui.m_aormationSpr:setVisible(true)
        self.ui.m_aormationSpr:setSpriteFrame(CCLoadSprite:call("loadResource","icon_battle_book.png"))
        self.ui.m_aormationSpr:removeAllChildren()
        local name = ''
        if isFunOpenByKey('formation_train') then
            local bagModel = FormationTrainCtr:getInstance():getBagModel()
            name = bagModel:getPageNameByIdx(self.m_aormationId)
        else
            name = CCCommonUtilsForLua:getPropByIdGroup("Aormation_info", self.m_aormationId, "name")
            name = _lang(name)
        end
        self.ui.txt_aormationName:setString(name)
    end
    self.command:saveAormationInfo(self.m_aormationId)
end
---------------------------------------------------------------------------------------------
--设置战技书
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:setBattleBook(ref)
    if not ref then
        return
    end
    self.m_aormationId = ""
    self.battleBookUuid = ref:getCString()
    if (self.battleBookUuid == "") then
        self.ui.txt_aormationName:setString(getLang('52512479'))
        self.ui.m_aormationSpr:setVisible(false)
        self.ui.m_aorSprCover:setVisible(true)
        self.ui.m_delBookBtn:setVisible(false)
    else
        self.ui.m_delBookBtn:setVisible(true)
        self.ui.m_aorSprCover:setVisible(false)
        self.ui.m_aormationSpr:setVisible(true)
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("set_book_name_pic"), "action")
        dict:setObject(CCString:create(self.battleBookUuid), "battleBookUuid")
        dict:setObject(self.ui.m_aormationSpr, "bookSpr")
        BattleBookCtl.getInstance():todoBattleBook(dict)
        self.ui.txt_aormationName:setString(dict:objectForKey("bookName"):getCString())
    end
    self.command:saveBattleBookUuid(self.battleBookUuid)
end
---------------------------------------------------------------------------------------------
-- 删除阵法
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:onClickDelBook(pSender, event)
    -- self.m_aormationId = ""
    -- self.battleBookUuid = ""
    -- self.ui.m_delBookBtn:setVisible(false)
    -- self.ui.txt_aormationName:setString(getLang('52512479'))
    -- self.ui.m_aormationSpr:setVisible(false)
    -- self.ui.m_aorSprCover:setVisible(true)
    self:setBattleBook(CCString:create(""))
    self:setAormationInfo(CCString:create(""))
end
---------------------------------------------------------------------------------------------
-- onClickModel -- 点击模型
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:onClickModel()
    if self.m_monsterNode then
        local petNode = self.m_monsterNode.m_aniNode
        local view = Drequire('game.NightCity.nightPet.NCPetModelDebug'):create(petNode)
        PopupViewController:addPopupView(view)
    end
end
---------------------------------------------------------------------------------------------
-- onShowMails -- 点击展示邮件
---------------------------------------------------------------------------------------------
function CombatPowerVerificationLayer:onShowMails()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("OnshowSecondChannelList"), "name")
    dict:setObject(CCString:create(34), "type")
    LuaController:call("openPopViewInLua", dict)
end
return CombatPowerVerificationLayer