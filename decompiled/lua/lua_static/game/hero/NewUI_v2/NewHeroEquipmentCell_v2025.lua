--[[
    NewHeroEquipmentCell_v2025
    英雄选装备Cell
]]

local NewHeroEquipmentCell_v2025 = class('NewHeroEquipmentCell_v2025', CCTableViewCell)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

local HERO_LABEL_TAG = 888

local ccud = cc.UserDefault:getInstance()


function NewHeroEquipmentCell_v2025:create( callback )
    local view = NewHeroEquipmentCell_v2025.new()
    CCBLoadFile('NewEquipmentDMSelectCell', view)
    if view:initView(callback) then
        return view
    end
end

function NewHeroEquipmentCell_v2025:initView( callback )
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.control = EquipRetrofitController:getInstance()
    self:registerScriptHandler(onNodeEvent)
    self:registerTouchFuncs()
    self.callback = callback
    self.m_openTabs = {}
    self.m_pros = {}

    CCCommonUtilsForLua:setButtonTitle(self.m_putOnBtn, getLang("119002"))--119002=装备
    
    self.m_cannotEquipLabel1:setString(getLang("52226965"))--119003=无法装备
    
    return true
end

function NewHeroEquipmentCell_v2025:registerTouchFuncs()
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.m_touchNode:registerScriptTouchHandler(onTouch)
    self.m_touchNode:setTouchEnabled(true)
    self.m_touchNode:setSwallowsTouches(false)
end

function NewHeroEquipmentCell_v2025:onTouchBegan( x, y )
    self.m_startTouchPt = cc.p(x, y)
    self._isTouchBegan = isTouchInside(self.m_touchNode,x,y)
    return self._isTouchBegan
end

function NewHeroEquipmentCell_v2025:onTouchMoved( x, y )

end

function NewHeroEquipmentCell_v2025:onTouchEnded( x, y )
    if type(x) == "table" then
        return
    end
    if (cc.pGetDistance(self.m_startTouchPt, cc.p(x, y)) > 10) then
        return
    end
    
    if self._isTouchBegan and isTouchInside(self.m_touchNode,x,y) then
        self:onTouchCell()
    end
end


function NewHeroEquipmentCell_v2025:refreshCell( info, idx, opens,fromView,heroId)

    self.m_equipNode:setVisible(false)
    self.m_equipNode1:setVisible(false)
    if info.cellType == "moreEquip" or info.cellType == "moreSuit" or info.cellType == "moreLongjing" then
        self.equipInfo = info
        self.m_equipNode1:setVisible(true)

        if info.cellType == "moreEquip" then
            local titleDialog = 0
            if self.equipInfo.equipType< 6 then
                titleDialog = 119014+self.equipInfo.equipType
            else
                titleDialog = 111664
            end
            self.m_lvLabel1:setString(getLang("119058",getLang(tostring(titleDialog))))
        elseif info.cellType == "moreLongjing" then
            self.m_lvLabel1:setString(getLang("111653"))
        else 
            self.m_lvLabel1:setString(getLang("190017"))
        end 
        
        local size = self.ccbNode:getContentSize()
        self.m_msgNode:setVisible(false)
        self.ccbNode:setContentSize(cc.size(size.width, 230))
        self.m_touchNode:setContentSize(cc.size(size.width, 230))
        self.m_mainNode:setPositionY(66)
    else
        self.m_equipNode:setVisible(true)
        self:refreshCell_comon(info, idx, opens,fromView,heroId)
        
    end 
end 

function NewHeroEquipmentCell_v2025:refreshCell_comon( info, idx, opens,fromView,heroId)
    -- 刷新cell

   
    self.equipInfo = info
    local minfo = info
    self.m_openTabs = opens
    self.m_uuid = info:call('getUuid')
    self.m_fromView = fromView
    self.m_heroId = heroId

    --展开处理
    local size = self.ccbNode:getContentSize()
    if self.m_openTabs[self.m_uuid] then
        self.m_msgNode:setVisible(true)
        self.ccbNode:setContentSize(cc.size(size.width, 480))
        self.m_touchNode:setContentSize(cc.size(size.width, 480))
        self.m_mainNode:setPositionY(318)

        --属性设置
        local isCanStrength = minfo:call('getCanStrength') and isFunOpenByKey("equipment_strengthen")
        local diags = minfo:getProperty('showDias')
	    local extraCount = minfo:getProperty("extraCount")
        local height = 0

        local effectMap = {}
        for i, diag in ipairs(diags) do
            local strengthLevel = 0
            if(isCanStrength) then
                strengthLevel = minfo:call('getStrengthLevel') 
            end
            local tmpInfo = minfo:call('getBuffStr', i, strengthLevel);
            local data = {name = getLang(diag), value = tmpInfo}
            if i > extraCount and extraCount > 0 then
                data.color = cc.c3b(66, 156, 224)
			end
            table.insert(effectMap, data)
        end

        if CCCommonUtilsForLua:isFunOpenByKey("gem") then
            local eHole = {}
            local eGems = {}
            eHole = EquipmentGemController:getEquipHoles(self.equipInfo:call("getHoles"))
            eGems = EquipmentGemController:getEquipGems(self.equipInfo:call("getGems"))
        
            for i = 1, 3 do
                if eHole[i] and eGems[i] then
                    local effectStr, _ = EquipmentGemController:getGemEffectValue(eGems[i], true)
                    table.insert(effectMap, {name = getLang(eGems[i].effect_dialog), value = effectStr, gemIcon = eGems[i].icon})
                end
            end
        end

        -- retrofit
        local retrofitCtr = EquipRetrofitController:getInstance()
        local open = retrofitCtr:isOpenRetrofit()
        open = open and self.equipInfo:call('getRetrofit')
        if open then
            local retrofitModel = retrofitCtr:getRetrofitModel()
            local attributes = retrofitModel:getRetrofitAttributes(self.equipInfo:call('getRetrofitAttrStr'), self.equipInfo:call('getEquipId'))
            for i,v in ipairs(attributes) do
                if v.effectId ~= '0' then
                    local name = table.concat({'Lv', v.lv, getLang(v.effectCfg.desc)}, '')
                    local value = DataController.LuaEffectController:getEffectFormatStr(v.effectCfg.effect, v.value)
                    local data = {name = name, value = value, }
                    table.insert(effectMap, data)
                end
            end
        end

        for i, effect in ipairs(effectMap) do
            local item = self.m_pros[i]
            if not item then
                item = Drequire('game.equipment.EquipmentDetailMove.EquipmentDMProsItem'):create()
                item:setParams({width = 350, scale = 0.8})
                self.m_nodePros:addChild(item)
                self.m_pros[i] = item
            end
            item:setVisible(true)
            height = height-item:getBoundingBox().height
            item:setPositionY(height)
            item:refresh(effect)
        end

        if #self.m_pros > #effectMap then
            for i=#effectMap, #self.m_pros do
                self.m_pros[i]:setVisible(false)
            end
        end
    else
        self.m_msgNode:setVisible(false)
        self.ccbNode:setContentSize(cc.size(size.width, 230))
        self.m_touchNode:setContentSize(cc.size(size.width, 230))
        self.m_mainNode:setPositionY(66)
    end
    --基本设置
    self.m_picNode:removeAllChildren()
    local dict = CCDictionary:create()
    dict:setObject(self.m_picNode, "node");
    local dict2 = CCDictionary:create()
    dict2:setObject(CCString:create(self.m_uuid), "eUuid")
    dict2:setObject(CCString:create("100"), "size")
    dict2:setObject(CCString:create("1"), "noStrengthLv");
    dict:setObject(dict2, "data")
    local suitStone = CCDictionary:create()
    dict2:setObject(suitStone, "suitStone")
    suitStone:setObject(CCInteger:create(-71), "y")
    suitStone:setObject(CCFloat:create(0.8), "scale")
    Drequire("game.equipment.EquipmentIcon"):create(dict)

    local nameStr = _lang(minfo:call('getName'))
    if(minfo:call('getStrengthLevel')>0 and isFunOpenByKey("equipment_strengthen"))then
        nameStr = nameStr..'+'..minfo:call('getStrengthLevel')
    end
    self.m_nameLabel:setString(nameStr)
    if (minfo:call('getSuitId') == 0 or not isFunOpenByKey("suit")) then
    
        self.m_lvLabel:setString(_lang("102203").." "..minfo:call('getLevel'))
        self.m_suitBtn:setVisible(false)
    else
        self.m_lvLabel:setString(_lang("102203").. " "..minfo:call('getLevel'))
        self.m_suitBtn:setVisible(true)
    end
    self.m_heroNode1:setVisible(false)

    -- 战斗力
    self.m_nameLabel:setPositionY(127)
    self.m_lvLabel:setPositionY(92)
    self.m_powerNode:setVisible(true)
    
    local dg_id = minfo:call('getEquipId')
    local site = minfo:call('getSite') -- 0~5：装备  6：龙晶
    local power = 0
    if site == 6 then
        power = EquipmentController:getLongJingPower(dg_id, self.m_uuid)
    else
        power = EquipmentController:getTotalEquipmentPower(self.equipInfo)
    end

    --如果新战力计算方式为0，则使用老战力方式计算，兼容老版本
    if power == 0 then
        power = EquipmentController:call("getInstance"):call("getEquipPowerByUuid", self.m_uuid)
    end
    self.m_powerLabel:setString(CC_CMDITOA(power))

    local owner = self.m_equipNode:getChildByTag(HERO_LABEL_TAG) 
    if not owner then
        owner = CCLabelIF:call("create")
        owner:call("setFontSize", 22)
        owner:setColor(cc.c3b(232, 190, 156))
        owner:setAnchorPoint(ccp(0, 0.5))
        owner:setPositionX(self.m_lvLabel:getPositionX() + self.m_lvLabel:getContentSize().width * self.m_lvLabel:getScaleX() + 10)
        owner:setPositionY(self.m_lvLabel:getPositionY())
        self.m_equipNode:addChild(owner)
        owner:setTag(HERO_LABEL_TAG)
    end
    if self.equipInfo:call("getBeOn") then
        local heroId = minfo:call("getHeroId")
        if heroId == "" then
            owner:call("setString", getLang("169702"))
        else
            local name = CCCommonUtilsForLua:getPropById(heroId, "title");
            owner:call("setString", getLang(name))
            
            -- 英雄头像
            local pic = HeroManager.getHeroHeadPicName(heroId)
            local spr = CCLoadSprite:call("createSprite", pic)
            spr:setScale(0.4)
            
            self.m_heroNode1:setVisible(true)
            self.m_heroPicNode1:removeAllChildren()
            self.m_heroPicNode1:addChild(spr)
        end
    else
        owner:call("setString", "")
    end
end

function NewHeroEquipmentCell_v2025:onTouchCell()
    -- 点击cell
    if  self.equipInfo.cellType == "moreEquip" or  self.equipInfo.cellType == "moreSuit" or  self.equipInfo.cellType == "moreLongjing" then
      
       -- CCSafeNotificationCenter:postNotification("NewEquipNewUseView_v2025:onSelectCell")
    else 
        self.m_openTabs[self.m_uuid] = not self.m_openTabs[self.m_uuid]
        CCSafeNotificationCenter:postNotification("NewEquipNewUseView_v2025:onSelectCell")
    end 
    
end

function NewHeroEquipmentCell_v2025:onClickSuitBtn()
    -- 点击套装
    EquipmentController:openSuitDetail(self.equipInfo:call('getSuitId'),self.equipInfo:call('getHeroId'))
end


function NewHeroEquipmentCell_v2025:onClickSelectGo()
	if self.equipInfo.cellType == "moreLongjing" then
        local colorPage = 1
        local uuid = EquipmentController:call("FindOnEquipBySite", 6)
        local tinfo = EquipmentController:call("getMyEquipInfoByUuid", uuid)
        if tinfo then
            colorPage = tinfo:call("getColor")
        end
    
        local EquipLongjingView = Drequire("game.longjing.EquipLongjingView")
        local view = EquipLongjingView:create(colorPage)
        PopupViewController:addPopupInView(view, true, false)
		return
	end

	local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_FORGE)    
	if buildId and tonumber(buildId) == 0 then
        --没有铁匠铺
        LuaController:flyHint("", "", getLang("106225"))
        return
    end
    local forge_qid = QueueController:call("getMinTimeQidByType",QueueType.TYPE_BUILDING,tostring(buildId))
    if forge_qid ~= QID_MAX then
        --铁匠铺在升级
        YesNoDialog:show(getLang("119975"))
        return
    end
	--if self.equipInfo.cellType == "moreEquip" then
		local dict = CCDictionary:create()
	    dict:setObject(CCString:create("EquipmentListView"), "name")
	    dict:setObject(CCString:create(tostring(equipType)), "site")
	    LuaController:call("openPopViewInLua", dict)
	-- else
	--     local dict = CCDictionary:create()
	--     dict:setObject(CCString:create("SuitListView"), "name")
	--     LuaController:call("openPopViewInLua", dict)
	-- end	
end 

function NewHeroEquipmentCell_v2025:onClickSelect()
     
    local function confirmFunc()
        if self.equipInfo.equipCall ~= nil then
            self.equipInfo.equipCall(self.equipInfo.m_equipUuid)
            PopupViewController:call("goBackPopupView")
        end
    end

	if self.m_fromView == 0 then 
        
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")

        if self.m_heroId == "" and self.equipInfo:call("getLevel") > playerInfo:getProperty("level") then
            CCCommonUtilsForLua:call("flyText", getLang("119040"))
            return 
        end 

        if self.m_heroId and self.m_heroId ~= ""  then 
            local heroList = HeroManager.getHeroInfo()
            local heroInfo = heroList[self.m_heroId]

             if heroInfo and  self.equipInfo:call("getLevel") > heroInfo.level then
                CCCommonUtilsForLua:call("flyText", getLang("169705"))
                return
             end 
        end 

        if self.equipInfo:call("getBeOn") == true then 
            if self.equipInfo:call("getHeroId") and tostring(self.equipInfo:call("getHeroId")) ~= "" and tonumber(self.equipInfo:call("getHeroId")) ~= 0 then
                if not CCCommonUtilsForLua:isFunOpenByKey("general_station_equip") and heroInfo.state == HeroState.Garrison then    --驻扎状态英雄提前判断    
                    LuaController:flyHint("", "", getLang("169736"))
                    return
                end
                local onwerName = CCCommonUtilsForLua:call("getPropById", self.equipInfo:call("getHeroId"),"title")
                local dialog = YesNoDialog:show(getLang("169703",getLang(onwerName)), confirmFunc)
                dialog:call("showCancelButton")
            else
                local dialog = YesNoDialog:show(getLang("169703",getLang("169702")), confirmFunc)
                dialog:call("showCancelButton")
            end  
            return
        end 
       
        self.equipInfo.equipCall(self.equipInfo.m_equipUuid)

        local  udString = "user_had_equip_"..self.equipInfo:call("getSite")
        ccud:setBoolForKey(udString, true);

    elseif self.m_fromView == 1 then
        PopupViewController:call("goBackPopupView")	-- body
    end 

	
    	
end 


function NewHeroEquipmentCell_v2025:onClickSelect1()
    local tagetHeroId = self.equipInfo.m_tagetHeroId
    if self.equipInfo:call("getHeroId") == tagetHeroId then --卸下
        EquipmentController:call("startTakeOffEquipment", tostring(self.equipInfo.m_equipUuid), tostring(tagetHeroId))
    else
        if self.equipInfo.equipPutOnFun then
            self.equipInfo.equipPutOnFun(self.equipInfo.m_equipUuid)
            return
        end

        local heroList = HeroManager.getHeroInfo()
        local heroInfo = heroList[self.equipInfo:call("getHeroId")]

        if not CCCommonUtilsForLua:isFunOpenByKey("general_station_equip") and heroInfo.state == HeroState.Garrison then    --驻扎状态英雄提前判断    
            LuaController:flyHint("", "", getLang("169735"))
            return
        end
        
        local function confirmFunc()
            if self.equipInfo.equipCall ~= nil then
                self.equipInfo.equipCall(self.equipInfo.m_equipUuid)
                PopupViewController:call("goBackPopupView")
            end
        end
        
        if self.equipInfo:call("getBeOn") == true then 
            if self.equipInfo:call("getHeroId") and tostring(self.equipInfo:call("getHeroId")) ~= "" and tonumber(self.equipInfo:call("getHeroId")) ~= 0 then
                if not CCCommonUtilsForLua:isFunOpenByKey("general_station_equip") and heroInfo.state == HeroState.Garrison then    --驻扎状态英雄提前判断    
                    LuaController:flyHint("", "", getLang("169736"))
                    return
                end
                local onwerName = CCCommonUtilsForLua:call("getPropById", self.equipInfo:call("getHeroId"),"title")
                local dialog = YesNoDialog:show(getLang("169703",getLang(onwerName)), confirmFunc)
                dialog:call("showCancelButton")
            else
                local dialog = YesNoDialog:show(getLang("169703",getLang("169702")), confirmFunc)
                dialog:call("showCancelButton")
            end  
        else
            if self.equipInfo.equipCall ~= nil then
                self.equipInfo.equipCall(self.equipInfo.m_equipUuid)
                -- PopupViewController:call("goBackPopupView")
            end
        end
    end
end 


function NewHeroEquipmentCell_v2025:onEnter()
    
end

function NewHeroEquipmentCell_v2025:onExit()
    
end

return NewHeroEquipmentCell_v2025