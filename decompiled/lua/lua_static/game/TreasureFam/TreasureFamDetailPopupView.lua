local TreasureFamDetailPopupView = class("TreasureFamDetailPopupView", function() return PopupBaseView:call("create") end)
TreasureFamDetailPopupView.__index = TreasureFamDetailPopupView

------------------------------------------

local TreasureFamReturnCmd = class("TreasureFamReturnCmd", LuaCommandBase)

function TreasureFamReturnCmd.create(name)
    MyPrint("TreasureFamReturnCmd.create")
    local ret = TreasureFamReturnCmd.new()
    ret:initWithName("cancel.treasureFam.collection")
    return ret
end

function TreasureFamReturnCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    MyPrint("TreasureFamReturnCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("treasure_fam_return_callback", params)
    return true
end
------------------------------------------

function TreasureFamDetailPopupView:create(info, level, robTimes, buyRobTimes)
	local view = TreasureFamDetailPopupView.new()
	Drequire("game.TreasureFam.TreasureFamDetailPopupView_ui"):create(view)
	if view:initView(info, level, robTimes, buyRobTimes) == false then
		return nil
	end
	return view
end

function TreasureFamDetailPopupView:initView( info, level, robTimes, buyRobTimes )
	CCLoadSprite:call("loadDynamicResourceByName", "newHero")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
	
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
    	if eventType == "began" then
    		return self:onTouchBegan(x, y)
    	-- elseif eventType == "moved" then  
    	-- 	return self:onTouchMoved(x, y)  
    	else  
    		return self:onTouchEnded(x, y)  
    	end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	self:refreshView(info, level, robTimes, buyRobTimes)
end

function TreasureFamDetailPopupView:refreshView(info, level, robTimes, buyRobTimes)
    self.m_info = info

    local myUid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
    if self.m_info.uid == "" then
        self.m_info.mineState = "0"
    elseif self.m_info.uid == myUid then
        self.m_info.mineState = "1"
    else
        self.m_info.mineState = "2"
    end


    self.m_curLevel = level
    self.robTimes = robTimes
    self.buyRobTimes = buyRobTimes
    
	if tonumber(self.m_info.mineState) == 2 then
        if self.m_info.isMarched == false then
            self.ui.m_okButton:setVisible(true)
        else
            self.ui.m_okButton:setVisible(false)
            if CCCommonUtilsForLua:isFunOpenByKey("treasure_fam_on_9") then 
                --自己占领矿后，仍可以掠夺其他人占领的矿
                self.ui.m_okButton:setVisible(true)
            end
        end
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("4512037"))
	elseif tonumber(self.m_info.mineState) == 1 then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("4512035"))
	elseif tonumber(self.m_info.mineState) == 0 then 
        if self.m_info.isMarched == false then
            self.ui.m_okButton:setVisible(true)
        else
            self.ui.m_okButton:setVisible(false)
        end
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("4512036"))
	end
    
    local index = self.m_info.infoDic.mineID
    local mineId = TreasureFamManager:getMineIdByIndexAndLevel( index, self.m_curLevel )
    local yieldStr = CCCommonUtilsForLua:getPropById(mineId, "yield")
    local yieldVec = string.split(yieldStr, "|")
    if #yieldVec < 1 then
        return
    end 
    self.m_speed = 0
    local addStr = ""
    local basicStr = ""
    for i=1, #yieldVec do
        local tmpVec = string.split(yieldVec[i], ";")
        if #tmpVec == 2 and i == 1 then 
            self.m_speed = tmpVec[2]
            local name = CCCommonUtilsForLua:getPropById(tmpVec[1], "name")
            basicStr = basicStr .. getLang(name) .. "X" .. tmpVec[2]
        elseif #tmpVec == 2 and i ~= 1 then
            local name = CCCommonUtilsForLua:getPropById(tmpVec[1], "name")
            addStr = addStr .. getLang(name) .. "X" .. tmpVec[2]
            if i ~= #tmpVec  then
                addStr = addStr .. ","
            end
        end
        
    end
    self.ui.m_desLabel1:setString(getLang("4512030")..self.m_speed.."/h")
    local name = CCCommonUtilsForLua:getPropById(mineId, "name")
    self.ui.m_titleLabel:setString(getLang(name))
    local maxTime = tonumber(CCCommonUtilsForLua:getPropById(mineId, "collection_time"))
    self.ui.m_desLabel2:setString(getLang("4512031")..CC_SECTOA(maxTime))
    local level = CCCommonUtilsForLua:getPropById(mineId, "level")
    local type = CCCommonUtilsForLua:getPropById(mineId, "type")
    local typeStr = ""
    if type == "1" then
        typeStr = getLang("2910530")
    elseif type == "2" then
        typeStr = getLang("221029")    
    end
    if addStr == "" then
        self.ui.m_desLabel3:setString(getLang("4512133",typeStr,level, basicStr)) --4512133={0}的{1}级秘宝矿物，采集时每小时可以产出{2}。
    else
        self.ui.m_desLabel3:setString(getLang("4512133",typeStr,level, basicStr .. "," .. getLang("4512134", addStr) )) -- 4512134=并且额外产出{0}
    end

    if tonumber(self.m_info.mineState) == 1 or tonumber(self.m_info.mineState) == 2 then
    	self.ui.m_playerNameLabel:setString(self.m_info.name)
    	self.m_collectionStartTime = tonumber(self.m_info.collectionStartTime)
    	self.ui:setTableViewDataSource("m_soldierList", self.m_info.soldiers)
        local picPath = self.m_info.pic
        if (picPath == "") then
            picPath = "g044.png"
        else
            picPath = picPath .. ".png"
        end
        -- local picVer = self.m_info.picVer
        local img = CCLoadSprite:call("createSprite", picPath)
    	CCCommonUtilsForLua:call("setSpriteMaxSize", img, 60, true)
        self.ui.m_playerIconNode:addChild(img)
        local headNode = cc.Node:create()
        if CCCommonUtilsForLua:call("isUseCustomPic", tonumber(self.m_info.m_picVer)) then
            self.m_headImgNode = HFHeadImgNode:call("create")
            local picVer = tonumber(self.m_picVer)
            local uid = tostring(self.m_id)
            local url = CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer)
            MyPrint("getCustomPicUrl",uid, picVer, url)
            self.m_headImgNode:call("initHeadImgUrl2", self.ui.m_playerIconNode, url, 1.0, 60, true)
        end
        
        
        local collection_time = tonumber(CCCommonUtilsForLua:getPropById(mineId, "collection_time"))
        local collectionStartTime = tonumber(self.m_info.collectionStartTime) / 1000
        self.m_endTime = collection_time + collectionStartTime
        
        if self.m_info.petDragonUid then
        	self.ui.m_dragonNode:setVisible(true)
            local dragonName = CCCommonUtilsForLua:getPropById(self.m_info.petDragonUid, "name")            
            local dragonLevel = self.m_info.petDragonLevel            
            local dragonIcon = CCCommonUtilsForLua:getPropById(self.m_info.petDragonUid, "head_icon") .. ".png"
            --龙皮肤
            if self.m_info.skinId then
                local _dict = CCDictionary:create()
                _dict:setObject(CCString:create(self.m_info.skinId),"skinId")
                local DragonSkinManager = Drequire("game.NewDragon.DragonSkin.DragonSkinManager")
                DragonSkinManager:setSkinBaseInfo(_dict)
                local _data = dictToLuaTable(_dict)
                if _data.name then
                    dragonName = _data.name
                end
                if _data.head_icon then
                    dragonIcon = _data.head_icon..".png"
                end
            end

            self.ui.m_dragonNameLabel:setString(getLang(dragonName))
            self.ui.m_dragonLvLabel:setString("Lv."..dragonLevel)
            local dragonImg = CCLoadSprite:call("createSprite", dragonIcon)
            CCCommonUtilsForLua:call("setSpriteMaxSize", dragonImg, 60, true)
            self.ui.m_dragonIconNode:addChild(dragonImg)
        else
        	self.ui.m_dragonNode:setVisible(false)
        end
        if self.m_info.generalId then 
        	self.ui.m_heroNode:setVisible(true)
            local heroPic = CCCommonUtilsForLua:getPropById(self.m_info.generalId, "pic") .. ".png"
            local heroImg = CCLoadSprite:call("createSprite", heroPic)
            CCCommonUtilsForLua:call("setSpriteMaxSize", heroImg, 60, true)
            self.ui.m_heroIconNode:addChild(heroImg)
            local heroName = CCCommonUtilsForLua:getPropById(self.m_info.generalId, "title")
            self.ui.m_heroNameLabel:setString(getLang(heroName))
            local heroLv = self.m_info.generalLevel
            self.ui.m_heroLvLabel:setString("Lv."..heroLv)
        else
        	self.ui.m_heroNode:setVisible(false)
        end
    elseif tonumber(self.m_info.mineState) == 0 then 
        self.ui.m_listNode:setVisible(false)
    end
end

function TreasureFamDetailPopupView:onOkButtonClick(  )
    local levelId = TreasureFamManager:getLevelIdByLevel(tonumber(self.m_curLevel))
    local battle_number = tonumber(CCCommonUtilsForLua:getPropById(levelId, "battle_number"))
    if tonumber(self.m_info.mineState) == 2 then
        if CCCommonUtilsForLua:getPropById(levelId, "safety_zone") == "1" then -- 安全区域 不可掠夺
            LuaController:flyHint("", "", getLang("E100326"))
        elseif tonumber(self.robTimes) ~= nil and tonumber(self.robTimes) <= 0 then -- 掠夺次数已用完 跳转到购买
            local view = Drequire("game.TreasureFam.TreasureFamBuyRobTimesView"):create(self.buyRobTimes, 0)
            PopupViewController:addPopupView(view)
        else
            if CCCommonUtilsForLua:isFunOpenByKey("new_battle_view_treasure_fam_lua") then
                local view = Drequire("game.CommonPopup.BattleView"):createViewForTreasureFam(TreasureFamType.TreasureFamMine, tonumber((self.m_info.infoDic.mineID)), self.m_info.uid, battle_number) -- TreasureFamMine = -102, // 秘境矿产
                if view ~= nil then
                    PopupViewController:call("addPopupInView", view)
                end
            else
                local dict = CCDictionary:create()
                dict:setObject(CCString:create(battle_number), "maxArmyLimit")
                dict:setObject(CCString:create((self.m_info.infoDic.mineID)), "mineIndex")
                dict:setObject(CCString:create(self.m_info.uid), "mineOwnerUuid")
                dict:setObject(CCString:create("OpenBattleMarchViewForTreasurePVP"), "name")
                LuaController:call("openPopViewInLua", dict)
            end
        end
    	self:call("closeSelf")
    elseif tonumber(self.m_info.mineState) == 1 then
        local cmd = TreasureFamReturnCmd.create()
        cmd:send()
    elseif tonumber(self.m_info.mineState) == 0 then 
        if CCCommonUtilsForLua:isFunOpenByKey("new_battle_view_treasure_fam_lua") then
            local view = Drequire("game.CommonPopup.BattleView"):createViewForTreasureFam(TreasureFamType.TreasureFamMine, tonumber((self.m_info.infoDic.mineID)), "", battle_number) -- TreasureFamMine = -102, // 秘境矿产
            if view ~= nil then
                PopupViewController:call("addPopupInView", view)
            end
        else
            local dict = CCDictionary:create()
            dict:setObject(CCString:create(battle_number), "maxArmyLimit")
            dict:setObject(CCString:create((self.m_info.infoDic.mineID)), "mineIndex")
            dict:setObject(CCString:create(""), "mineOwnerUuid")
            dict:setObject(CCString:create("OpenBattleMarchViewForTreasurePVP"), "name")
            LuaController:call("openPopViewInLua", dict)
        end
        self:call("closeSelf")
    end
end

function TreasureFamDetailPopupView:onResetButtonClick(  )

end

function TreasureFamDetailPopupView:onLeaveButtonClick(  )
end

function TreasureFamDetailPopupView:onCloseButtonClick(  )
	self:call("closeSelf")
end

function TreasureFamDetailPopupView:onTouchBegan( x,y )
	return true
end

function TreasureFamDetailPopupView:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_touchNode, x, y) then 
		self:call("closeSelf")
	end
end

function TreasureFamDetailPopupView:getCallback(  )
	PopupViewController:call("removeAllPopupView")
end

function TreasureFamDetailPopupView:getAttackCallback( params )
	local tbl = dictToLuaTable(params)
	dump(tbl, "TreasureFamDetailPopupView:getAttackCallback1111")
    if tbl.otheruse then
        if tbl.otheruse == "1" then 

        elseif tbl.otheruse == "2" then

        end
    else
        self:call("closeSelf")
    end
end

function TreasureFamDetailPopupView:update( dt )
	if self.m_endTime then 
		local now = getTimeStamp()
		local remainTime = self.m_endTime - now
		if remainTime > 0 then 
			self.ui.m_playerNumLabel1:setString(CC_SECTOA(remainTime))
			local collectedNum = math.floor(self.m_speed * (now - tonumber(self.m_info.collectionStartTime) / 1000)/3600)
			self.ui.m_playerNumLabel2:setString(collectedNum)
		end
	end
end

function TreasureFamDetailPopupView:getReturnCallback( params )
    local tbl = dictToLuaTable(params)
    dump(tbl, "TreasureFamDetailPopupView111")
    local view = Drequire("game.TreasureFam.TreasureFamReturnResultView"):create(tbl)
    PopupViewController:addPopupView(view)
    self:call("closeSelf")
end

function TreasureFamDetailPopupView:onEnter(  )
	--self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    if self.m_entryId then
        unscheduleLuaScriptFunc(self.m_entryId)
        self.m_entryId =  nil 
    end
    self.m_entryId = scheduleLuaScriptFunc(self, self.update)
	registerScriptObserver(self, self.getCallback, "reset_treasure_fam_complete")
	registerScriptObserver(self, self.getAttackCallback, "treasure_fam_attack_callback")
    registerScriptObserver(self, self.getReturnCallback, "treasure_fam_return_callback")
end

function TreasureFamDetailPopupView:onExit(  )
	--self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    if self.m_entryId then
        unscheduleLuaScriptFunc(self.m_entryId)
        self.m_entryId = nil
    end
	unregisterScriptObserver(self, "reset_treasure_fam_complete")
	unregisterScriptObserver(self, "treasure_fam_attack_callback")
    unregisterScriptObserver(self, "treasure_fam_return_callback")
end

return TreasureFamDetailPopupView
