--[[ 
    邮件控制类
    2019.10.18   Awen
 ]]

local MailManager = class("MailManager")
local MailExtraManager = require('game.Mail.extra.MailExtraManager')
local _instance = _instance or nil

---------------------------------------
-- 获取战报信息：领主、英雄、龙、魔法、阵法
local BattleReportInfoCmd = class("BattleReportInfoCmd", LuaCommandBase)
function BattleReportInfoCmd.req(combatReportId, isAtk, detailType)
    -- Dprint("BattleReportInfoCmd.req", combatReportId, tostring(isAtk), detailType)
    if string.isNilOrEmpty(combatReportId) then
        return
    end
    
    local ret = BattleReportInfoCmd.new()
    ret:initWithName("combatReportV2")
    ret:putParam("reportUid", CCString:create(combatReportId))
    if isAtk then
        ret:putParam("side", CCString:create("attack"))
    else
        ret:putParam("side", CCString:create("def"))
    end
    ret:putParam("detailType", CCString:create(detailType))
    ret:send()
end

function BattleReportInfoCmd:handleReceive( dict )
    local tbl, params = self:parseMsg(dict, true)
    -- Dprint("BattleReportInfoCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end
    
    MailManager.getInstance().ackInfo(tbl)
    return true
end
--------------------------
-- 获取车身信息
local BattleReportHelperDetailCmd = class("BattleReportHelperDetailCmd", LuaCommandBase)
function BattleReportHelperDetailCmd.req(reportUid)
    -- Dprint("BattleReportHelperDetailCmd.req", reportUid)
    local ret = BattleReportHelperDetailCmd.new()
    ret:initWithName("combatHelperDetail")
    ret:putParam("reportUid", CCString:create(reportUid))
    ret:send()
end

function BattleReportHelperDetailCmd:handleReceive( dict )
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    
    CCSafeNotificationCenter:postNotification("MailBattleReportDetailView:refreshHead", params)
    return true
end

---------------------------------------
function MailManager.getInstance()
    if not _instance then 
        _instance = MailManager.new() 
    end
    return _instance
end

function MailManager:ctor()
    
end

function MailManager:purge()
    _instance = nil
end

-- 处理C++调用
function MailManager:fireEventRef( key, dict )
    -- Dprint('MailManager:fireEvenntRef key='..key)
    if dict == nil then return end
    
    if key == "getCommonView" then   --获得通用邮件
        local mailInfo = dict:objectForKey("mailInfo")
        if mailInfo == nil then
            return 
        end
       
        local content = mailInfo:getProperty("contents")
        local vector = string.split(content,"|")
        
        if #vector > 0 and vector[1] == "52793287" or vector[1] == "52793288"  then
            local view = Drequire("game.Mail.MailNewAllianceBossNotice").create(mailInfo)
            if view then
                dict:setObject(view, "view")
            end
        elseif  #vector > 0 and vector[1] == "52793289"then
            local view = Drequire("game.Mail.MailNewAllianceBossReward").create(mailInfo)
            if view then
                dict:setObject(view, "view")
            end
        elseif  #vector > 0 and (vector[1] == "52793450" or vector[1] == "52793451") then
            local view = Drequire("game.Mail.MailNewRewardView").create(mailInfo, {showType = 1})
            if view then
                dict:setObject(view, "view")
            end
        else
            local view = Drequire("game.Mail.common.MailCommonView").create(mailInfo)
            if view then
                dict:setObject(view, "view")
            end
        end
       
    elseif key == "openBattleBossReportView" then   --新联盟boss战报
        local view = Drequire("game.Mail.MailBattleBossReportView").create(dict:objectForKey("mailInfo"))
        if view then
            dict:setObject(view, "view")
        end
    elseif key == "setSimpleBattleReportView" then  --设置简洁战报
        local _node = dict:objectForKey("node")
        if _node then
            local _child = _node:getChildByTag(25)
            if nil == _child then
                _child = Drequire("game.Mail.MailBattleReportNode").MailBattleReportNode.create(dict:objectForKey("mailInfo"), dict:objectForKey("data"))
                _child:setTag(25)
                _node:addChild(_child)
            end
            if CCCommonUtilsForLua:isIosAndroidPad() then
                _child:setScale(2.4)
                dict:setObject(CCString:create(tostring(_child:getHeight() * 2.4)), "height")
            else
                dict:setObject(CCString:create(tostring(_child:getHeight())), "height")
            end
        end

    elseif key == "setMoraleNode" then  --设置士气加长
        local _node = dict:objectForKey("node")
        if _node then
            local _child = Drequire("game.Mail.MailBattleReportMoraleNode").create(dict:objectForKey("data"))
            if CCCommonUtilsForLua:isIosAndroidPad() then
                _child:setScale(2.4)
                dict:setObject(CCString:create(tostring(_child:getHeight() * 2.4)), "height")
            else
                dict:setObject(CCString:create(tostring(_child:getHeight())), "height")
            end
            _node:addChild(_child)
        end
    elseif key == "setMVPNode" then --设置属性MVP
        local _node = dict:objectForKey("node")
        if _node then
            local _data = dict:objectForKey("data")
            local _mailInfo = dict:objectForKey("mailInfo")
            local _child = nil
            -- 寒霜之战 npc 不显示战斗详情图
            local holylandBattleType = _mailInfo:getProperty("holylandBattleType")
            if  holylandBattleType == 2 then
                return
            end
            local extraManager = MailExtraManager:getInstance()
            if extraManager:isMailOpen(_mailInfo) or  CCCommonUtilsForLua:isFunOpenByKey("Green_VisualBattleReport_Test") then
                _child = Drequire('game.Mail.extra.MailExtraMVPNode'):create(_mailInfo, _data)
            else
               _child = Drequire('game.Mail.MailBattleReportMVPNode'):create(_mailInfo, _data)
            end
            if not _child then
                dict:setObject(CCString:create(tostring(0)), 'height')
            else
                _node:addChild(_child)
                dict:setObject(CCString:create(tostring(_child:getHeight())), 'height')
            end
        end
    elseif key == "setPlayerCellWin" then
        local _node = dict:objectForKey("node")
        if _node then
            local _data = dict:objectForKey("data")
            local _mailInfo = dict:objectForKey("mailInfo")
            local dicData = dictToLuaTable(_data)
            local isAtk = tonumber(dicData.isAtk) == 1
         
            local maxCtWin = tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config","san_fight","k5"))
            local winNum = 0
            if isAtk then
                local attUser =dictToLuaTable(_mailInfo:getProperty("attUser"))
                winNum = tonumber(attUser.ctWinNum)
            else
                local defUser = dictToLuaTable(_mailInfo:getProperty("defUser"))
                winNum = tonumber(defUser.ctWinNum)
            end
            if winNum >= maxCtWin then
                 local iconSpr = CCLoadSprite:createSprite("zhanbao_liansheng.png")
                if iconSpr then
                    iconSpr:setAnchorPoint(0.5,0.5)
                    _node:addChild(iconSpr)
                end
                local label = CCLabelIF:call("create1", "x"..winNum)
                label:call("setFontSize", 20)
                label:call("setColor",cc.c3b(0,0,0))
                label:setPositionY(-15)
                _node:addChild(label)
            end
        end
    elseif key == "setPlayerCellNode" then 
        local _node = dict:objectForKey("node")
        if _node then
            local _data = dict:objectForKey("data")
            local _mailInfo = dict:objectForKey("mailInfo")
            local _child = nil
     
            -- local holylandBattleType = _mailInfo:getProperty("holylandBattleType")
            -- if  holylandBattleType == 2 then
            --     return
            -- end
            local extraManager = MailExtraManager:getInstance()
            
            _child = Drequire('game.Mail.extra.MailExtraPlayerNode'):create(_mailInfo, _data)
          
            if not _child then
                dict:setObject(CCString:create(tostring(0)), 'height')
            else
                _node:addChild(_child)
                dict:setObject(CCString:create(tostring(_child:getHeight())), 'height')
            end
        end
      elseif key == "setBattleReportNode" then 
        local _node = dict:objectForKey("node")
        if _node then
            local _data = dict:objectForKey("data")
            local _mailInfo = dict:objectForKey("mailInfo")
            local _child = nil

            local extraManager = MailExtraManager:getInstance()
            
            _child = Drequire('game.Mail.extra.MailExtraBattleReportNode'):create(_mailInfo, _data)
          
            if not _child then
                dict:setObject(CCString:create(tostring(0)), 'height')
            else
                _node:addChild(_child)
                dict:setObject(CCString:create(tostring(_child:getHeight())), 'height')
            end
        end
    elseif key == "getPlayerName" then
         local nodeId = dict:objectForKey("nodeId")
        if nodeId then
            local data = dictToLuaTable(dict)
            local nodeCfg = HolyLandController.getInstance():getConfigModel():getCityConfigByIndex(data.nodeId)
            if nodeCfg then
                dict:setObject(CCString:create(getLang(nodeCfg.name)), 'name')
            end
        end
      
    elseif key == "openDetailView" then --打开战报详情
        local view = Drequire("game.Mail.detail.MailBattleReportDetailView").create(dict:objectForKey("mailInfo"))
        PopupViewController:addPopupView(view)

    elseif key == "setBattleReportView2PNG" then
        local node = dict:objectForKey("node")
        local height = atoi(dict:valueForKey("listHeight"):getCString())
        local createTime = atoi(dict:valueForKey("createTime"):getCString())  
        Drequire("game.Mail.MailBattleReport2PNG"):createPNGByNode(node,height,createTime)
	elseif key == "setWorldBossNode" then
        local bossId = dict:valueForKey("bossId"):getCString()
        local bossNode = Drequire("game.Mail.MailBattleReportBossNode").new(bossId)
        dict:setObject(bossNode, "bossNode")
    elseif key == "openWorldCupBossView" then --世界杯boss战报
        local view = Drequire("game.Mail.MailWorldCupBossView").create(dict:objectForKey("mailInfo"))
        if view then
            dict:setObject(view, "view")
        end
    elseif key == "open_MailGiftReadPopUpView" then --邮件送礼
        local view = Drequire("game.Mail.MailGiftReadView").create(dict:objectForKey("mailInfo"))
        if view then
            dict:setObject(view, "view")
        end
    elseif key == "L_WorldBossResultMailView" then -- 世界boss新战报
        local view = Drequire("game.Mail.WorldBossResultMailView").create(dict:objectForKey("mailInfo"))
        if view then
            dict:setObject(view, "view")
        end
    elseif key == "setNewBattleReportView" then  --新战报
        local _node = dict:objectForKey("node")
        if _node then
            local _child = _node:getChildByTag(251)
            if nil == _child then
                _child = Drequire('game.NewBattleReport.NewBattleReportView'):create(dict:objectForKey("mailInfo"), dict:objectForKey("data"), dict:objectForKey("tipParent"))
                _child:setTag(251)
                _node:addChild(_child)
            end
            if CCCommonUtilsForLua:isIosAndroidPad() then
                _child:setScale(2.4)
                dict:setObject(CCString:create(tostring(_child:getHeight() * 2.4)), "height")
            else
                dict:setObject(CCString:create(tostring(_child:getHeight())), "height")
            end
        end
    end
end

function MailManager:setMailInfo(info)
    self.m_mailInfo = info
end

function MailManager:getMailInfo()
    return self.m_mailInfo
end

function MailManager:getMailCombatReportId()
    if self.m_mailInfo then
        return self.m_mailInfo:getProperty("combatReportId")
    end
    return ""
end

-- 跳转到玩家在世界上的点
function MailManager:gotoWorldPoint(userInfo)
    Dprint('MailManager.gotoWorldPoint')
    if self.m_mailInfo and userInfo then
        MailController:call("stopReturnToChat")
        local pos = atoi(userInfo.pointId)
        WorldController:call("getInstance"):setProperty("openTargetIndex", pos) 
        local pt = WorldController:call("getPointByIndex", pos)
        local serverType = self.m_mailInfo:getProperty("serverType")
        local curServerType = GlobalData:call("shared"):getProperty("serverType")
        if serverType >= ServerType.SERVER_BATTLE_FIELD then
            local mapType = WorldController:call("getMapTypeByServerType", serverType)
            pt = WorldController:call("getPointByMapTypeAndIndex", pos, mapType)
            if curServerType <= ServerType.SERVER_TEST then
                YesNoDialog:show(getLang("140195"), nil)    --140195=您已回到原王国，无法查看
                return
            end
        end
       
        local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()

      if(serverType ==  ServerType.SERVER_SKY_BATTLEFIELD  or serverType ==  ServerType.SERVER_SKY_BATTLEFIELD_TEST) and SkyBattlefieldController:isSkyBattlefield() then 

      else 
            if serverType < ServerType.SERVER_BATTLE_FIELD and curServerType >= ServerType.SERVER_BATTLE_FIELD then
                YesNoDialog:show(getLang("115869"), nil)    --115869=跨服战场中无法使用此功能
                return
            end
      end 
      
       

        if userInfo.serverId then
            GlobalData:call("shared"):getProperty("playerInfo"):setProperty("currentServerId", userInfo.serverId)
        end

        local sceneId = SceneController:call("getCurrentSceneId")
        if sceneId == SCENE_ID_WORLD then
            WorldMapView:call("instance"):call("gotoTilePoint", pt)
        else
            local index = WorldController:call("getIndexByPoint", pt)
            SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, index)
        end

        PopupViewController:call("forceClearAll", true)
    end
end

-- 获得领主头像和名称
function MailManager:getHeadAndName(user, size, mailInfo)
    -- dump(user, 'MailManager.getHeadAndName')
    if user then
        local _mailInfo = mailInfo or self.m_mailInfo
        local _name = ""
        local _picStr = ""
        local _picVer = 0
        local _picFraId = ""
        local _picUid = ""

        if user.monster then
            local battleType = _mailInfo:getProperty("battleType")
            if battleType == eBattleType.eBattleType_GENERAL_AWAKE_CHALLENGE_FIGHT
            or battleType == eBattleType.eBattleType_VAMPIRE_FIGHT
            then -- 英雄觉醒试炼战报
                _picStr = "HAT_mail_build_icon_2.png"
                _name = getLang("683595")
            elseif battleType == eBattleType.eBattleType_POWER_VERIFY_FIGHT then
                _picStr = "tile_pop_icon21.png"
                local allData = luaXmlController:getGroupByKey('luaxml_power_verify')
                local monsterData = allData[user.uid]
                if monsterData then
                    _name = getLang(monsterData.name)
                end
            else
                _name = CCCommonUtilsForLua:call("getNameById", user.uid)
                _picStr = string.format("%s.png", HeiqishiNewSkinController:call("getInstance"):call("tile_pop_icon21"))
            end
        elseif user.npcId then
            local _npc = user.npcId
            local battleType = _mailInfo:getProperty("battleType")
            local _pointType = _mailInfo:getProperty("pointType")
            if _pointType == WorldCityType.Barbarian then	--44野蛮人城堡
                local _id = _mailInfo:getProperty("barbarionConfigId")
                _picStr = string.format("%s.png", CCCommonUtilsForLua:call("getPropById", _id, "head"))
                _name = CCCommonUtilsForLua:call("getNameById", _id)

            elseif _pointType == WorldCityType.NeutralLand_Tower then	-- 中立地带哨塔
                _picStr = string.format("%s.png", CCCommonUtilsForLua:call("getPropById", _npc, "icon"))
                _name = CCCommonUtilsForLua:call("getNameById", _npc)

            elseif battleType == 10 or battleType == 11 then
                _picStr = string.format("%s.png", CCCommonUtilsForLua:call("getPropById", _npc, "headshot"))
                local _diff = CCCommonUtilsForLua:call("getPropById", _npc, "difficulty")
                _name = CCCommonUtilsForLua:call("getNameById", _npc)
                if "1" == _diff then
                    _name = _name .. getLang("169031")	--169031=简单
                elseif "1" == _diff then
                    _name = _name .. getLang("169032")	--169032=中等
                elseif "1" == _diff then
                    _name = _name .. getLang("169033")	--169033=困难
                end

            elseif battleType == 14 then	--新英雄试炼
                local _groupId = _mailInfo:getProperty("trainingStage")
                local _stage = _mailInfo:getProperty("dragonTowerLevel")
                local _xmlData = CCCommonUtilsForLua:getGroupByKey("test_hero_checkpoint")
                for _,v in pairs(_xmlData or {}) do
                    if atoi(v.group) == _groupId and atoi(v.checkpointid) == _stage then
                        _name = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","general_base",v.heroid,"name"))
                        _picStr = string.format("%s.png", CCCommonUtilsForLua:call("getPropByIdGroup","general_base",v.heroid,"pic"))
                        break
                    end
                end   
                
            elseif battleType == 17 then	--营地
                local _stage = _mailInfo:getProperty("dragonTowerLevel")
                if _stage > 0 then
                    local _heroId = CCCommonUtilsForLua:call("getPropByIdGroup","camp_base",tostring(_stage),"hero")
                    if _heroId then
                        _name = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","general_base",_heroId,"name"))
                        _picStr = string.format("%s.png", CCCommonUtilsForLua:call("getPropByIdGroup","general_base",_heroId,"pic"))
                    end
                end
            elseif battleType == 23 then --名城第一阶段
                local buildingId = _mailInfo:getProperty("buildingId")
                local name = CCCommonUtilsForLua:call("getPropByIdGroup", "dark_civilization", buildingId, "army_name")
                _name = getLang(name)
                
            elseif _pointType == WorldCityType.nationalwar_buff_building 
            or _pointType == WorldCityType.SA_CHANCEL 
            or _pointType == WorldCityType.SA_TOWER_CURSE
            or _pointType == WorldCityType.SA_SPRING then -- 八国国战祝福塔（后端想做成通用）
                _picStr = CCCommonUtilsForLua:call("getPropById", _npc, "building_pic")
                _name = getLang(CCCommonUtilsForLua:call("getPropById", _npc, "building_dialog"))
            elseif battleType == 27 then -- 巨龙s8 三个资源建筑打NPC
                _picStr = "DBSE_monster_icon.png"
                _name = getLang("10200490")
            else
                _picStr = string.format("%s_common.png", CCCommonUtilsForLua:call("getPropById", _npc, "icon_monster"))
                _name = CCCommonUtilsForLua:call("getNameById", _npc)

            end

        else
            if user.name then
                _name = user.name
            end
    
            if user.pic then
                _picStr = user.pic
            end
            if user.picVer then
                _picVer = user.picVer
            end
            if user.uid then
                _picUid = user.uid
            end
            if user.picfraId then
                _picFraId = user.picfraId
            end
            if _picStr == "" then
                _picStr = "g044.png"
            else
                _picStr = string.format("%s.png", _picStr)
            end
        end
        if size then
            return _name, CCCommonUtilsForLua:call("makeUserHeadIcon", _picUid, _picStr, _picFraId, atoi(_picVer), atoi(size))
        else
            return {name = _name, uid = _picUid, pic = _picStr, picVer = _picVer, picfraId = _picFraId}
        end
    end
end

-- 请求领主信息
function MailManager:reqGeneralsInfo(isAtk)
    BattleReportInfoCmd.req(self:getMailCombatReportId(), isAtk, "lordInfo")
end

-- 请求英雄信息
function MailManager:reqHeroInfo(isAtk)
    BattleReportInfoCmd.req(self:getMailCombatReportId(), isAtk, "newGeneralInfo")
end

-- 请求龙信息
function MailManager:reqDragonInfo(isAtk)
    BattleReportInfoCmd.req(self:getMailCombatReportId(), isAtk, "dragonInfo")
end

-- 请求魔法信息
function MailManager:reqMagicInfo(isAtk)
    BattleReportInfoCmd.req(self:getMailCombatReportId(), isAtk, "magicInfoDetail")
end

-- 请求阵法信息
function MailManager:reqTacticalInfo(isAtk)
    BattleReportInfoCmd.req(self:getMailCombatReportId(), isAtk, "aormationDetail")
end

--新阵法
function MailManager:reqFormationInfo(isAtk)
    BattleReportInfoCmd.req(self:getMailCombatReportId(), isAtk, "formationDetail")
end

-- 获取车身信息
function MailManager:reqBattleHelpDetail(reportUid)
    BattleReportHelperDetailCmd.req(reportUid)
end

-- 处理返回
function MailManager.ackInfo(data)
    local _infoDic = data.infoDic
    if _infoDic.detailType == "lordInfo" then
        local view = Drequire("game.Mail.MailBattleReport2GeneralsView").create(data)
        PopupViewController:addPopupView(view)

    elseif _infoDic.detailType == "newGeneralInfo" then
        local view = Drequire("game.Mail.MailBattleReport2HeroView").create(data)
        PopupViewController:addPopupView(view)

    elseif _infoDic.detailType == "dragonInfo" then
        local view = Drequire("game.Mail.MailBattleReport2DragonView").create(data)
        PopupViewController:addPopupView(view)

    elseif _infoDic.detailType == "magicInfoDetail" then
        local view = Drequire("game.Mail.MailBattleReport2MagicView").create(data)
        PopupViewController:addPopupView(view)
        
    elseif _infoDic.detailType == "aormationDetail" then
        local view = Drequire("game.Mail.MailBattleReport2TacticalView").create(data)
        PopupViewController:addPopupView(view)
    elseif  _infoDic.detailType == "formationDetail" then
        local view = Drequire("game.formationTrain.common.FTBattleReportDetail").create(data)
        PopupViewController:addPopupView(view)
    end
end

function MailManager:getShowEffect(dataEffect, isAtk)
    local _data = {}
    local effectMap = GeneralManager:call("getInstance"):getProperty("GeneralAttMap")
	for k,v in pairs(effectMap or {}) do
		if v:getProperty("bMail") then
			
			local bAttack = v:getProperty("bAttack")
			local bDefence = v:getProperty("bDefence")

			local effectStr = v:getProperty("effect")
			local valueLeft = 0
			local valueRight = 0
			for i,v in ipairs(string.split(effectStr, "|") or {}) do
				local list = string.split(v, ";")
				local d = dataEffect[list[1]]
				if d then
					if d.left then 
						if (isAtk and bAttack) or (not isAtk and bDefence) then
							valueLeft = valueLeft + d.left
						end
					end
					if d.right then
						if (isAtk and bDefence) or (not isAtk and bAttack) then
							valueRight = valueRight + d.right
						end
					end
				end
			end

			if valueLeft > 0 or valueRight > 0 then
				local _name = v:getProperty("name")
				if _name ~= "" then
					table.insert(_data, {
						name = _name, 
						order = v:getProperty("mail_order"), 
						type = v:getProperty("show"), 
						mark = v:getProperty("buff"), 
						valueLeft = valueLeft, 
						valueRight = valueRight,
					})
				end
			end
		end
	end

    table.sort(_data, function(a, b)
		return a.order < b.order
    end)
    
    return _data
end

function MailManager:getLordEffectData()
    if not self.m_lordEffectData then
        local xmlData = CCCommonUtilsForLua:getGroupByKey("fight_module_snapshot")
        if xmlData then
            self.m_lordEffectData = {}
            for _, v in pairs(xmlData) do
                table.insert(self.m_lordEffectData, v)
            end
            table.sort(self.m_lordEffectData, function(a, b) return tonumber(a.order) < tonumber(b.order) end)
        end
    end
    if not self.m_lordEffectData then
        return {}
    end
    return self.m_lordEffectData
end

return MailManager
