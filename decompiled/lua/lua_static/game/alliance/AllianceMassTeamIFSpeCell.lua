local AllianceMassTeamIFSpeCell = class("AllianceMassTeamIFSpeCell", function()
    return cc.Layer:create()
end)

function AllianceMassTeamIFSpeCell:create(_type, itemId, value, isShow,getByGift)
    local ret = AllianceMassTeamIFSpeCell.new()
    if ret:init(_type, itemId, value, isShow,getByGift) == false then
        return nil
    end
    return ret
end

function AllianceMassTeamIFSpeCell:init(_type, itemId, value, isShow,getByGift)
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/ResUpCell02ForLua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("AllianceMassTeamIFSpeCell loadccb error")
        return nil
    end
    self:setContentSize(nodeccb:getContentSize())
    self:addChild(nodeccb)
	
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    nodeccb:registerScriptHandler(onNodeEvent)
   	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    self:setSwallowsTouches(false)

    self.m_type = _type
    self.m_itemId = itemId
    self.m_value = value
    self.tmpNum = 0
    self.m_isShow = isShow
    self.m_getByGift = getByGift
    Dprint("AllianceMassTeamIFSpeCell:init _type = %d, itemId = %d, value = %d, isShow = %d, getByGift = %d", _type, itemId, value, isShow, getByGift)
    self.m_isOk = true
    self.m_buildId = 0
    self.m_gotoBuildId = 0
    self.m_parentType = 0
    self.m_createInfo = ""
    self.tmpTime = 0
    self.m_tmpName = ""
    self:refresh()
    return true
end

function AllianceMassTeamIFSpeCell:refresh()
    local tmpCellName = "";
    local tmpCellValue = 0;
    local tmpSumValue = 0;
    local tmpCurValue = 0;
    self.m_isOk = false;
    self.m_value2Label:setString("");
    
    local picName = "";
    if (self.m_type == 0) then--资源
        picName = CCCommonUtilsForLua:call("getResourceIconByType",self.m_itemId);
        tmpCellName = CCCommonUtilsForLua:call("getResourceNameByType",self.m_itemId);
        tmpCellValue = self.m_value;
        self.m_isOk = CCCommonUtilsForLua:call("isEnoughResourceByType",self.m_itemId, self.m_value);
        tmpSumValue = CCCommonUtilsForLua:call("getCurResourceByType",self.m_itemId);
    elseif (self.m_type == 1) then--道具
        local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(self.m_itemId));
        tmpCellName = toolInfo:call("getName");--getLang(toolInfo.name);
        tmpCellValue = self.m_value;
        picName = toolInfo:getProperty("icon")..".png";
        tmpSumValue = toolInfo:call("getCNT");
        if (tmpSumValue >= tmpCellValue) then
            self.m_isOk = true;
        end
    elseif (self.m_type == 2) then--建筑
        local buildId = self.m_itemId;
        local lv = buildId%1000;
        buildId = buildId-lv;
        local buildDict = LocalController:call("shared"):call("DBXMLManager"):call("getObjectByKey",tostring(buildId));
        local name = buildDict:valueForKey("name"):getCString();
        tmpCellName = getLang(name);
        tmpCellValue = lv;
        if (FunBuildController:call("isExistBuildByTypeLv", buildId, lv)) then
            self.m_isOk = true;
        end
        picName = buildDict:valueForKey("pic"):getCString();
        if(GlobalData:call("shared"):getProperty("contryResType")==0) then
            picName = picName..".png";
        else
            picName = picName.."_"..CC_ITOA(GlobalData:call("shared"):getProperty("contryResType"))..".png";
        end
        if (self.m_isShow) then
            picName = "build_icon.png";
        end
        if(not self.m_isOk) then
            self.m_gotoBuildId = FunBuildController:call("getMaxLvBuildByType", buildId);
        end
        if(self.m_itemId == 422030) then
            self.m_gotoBuildId = SPE_BUILD_QIJI;
        end
    elseif (self.m_type == 3) then--没有空闲队列
        picName = "icon_time.png";
        local qinfo = QueueController:call("getQueueInfoByQid", self.m_value)
        local key = qinfo:getProperty("key")
        local qType = qinfo:getProperty("type")
        self.tmpTime = qinfo:getProperty("finishTime") - LuaController:call("getWorldTime");

        if (qType == QueueType.TYPE_BUILDING) then
            local bInfo = FunBuildController:call("getFunbuildForLua", atoi(key));
            if (bInfo:getProperty("state") == FUN_BUILD_UPING) then
                tmpCellName = getLang("102273", getLang(bInfo:getProperty("name")));
            elseif (bInfo:getProperty("state") == FUN_BUILD_CREATE) then
                tmpCellName = getLang("102274", getLang(bInfo:getProperty("name")));
            end
        elseif (qType == QueueType.TYPE_SCIENCE) then
            local scId = QueueController:call("getInstance"):call("callgetItemId",key);
            local scName = CCCommonUtilsForLua:call("getNameById", tostring(scId));
            tmpCellName = getLang("102273", scName);
        end
        tmpCellValue = self.m_value;
        self.m_isOk = false;
        MyPrint("tmpCellName ",tmpCellName)
        MyPrint("tmpCellValue",tmpCellValue)
    elseif (self.m_type == 4) then
        if (self.m_itemId == RewardType.R_POWER) then
            picName = "icon_combat.png";
        elseif (self.m_itemId == RewardType.R_EXP) then
            picName = "icon_exp.png";
        end
        tmpCellName = "";
        tmpCellValue = self.m_value;
        self.m_isOk = false;
    elseif (self.m_type == 5) then
        picName = "book.png";
        tmpCellValue = self.m_value;
        
        local name = CCCommonUtilsForLua:call("getNameById", tostring(self.m_itemId))
        tmpCellName = getLang("121989", name, CC_ITOA(self.m_value));
        self.m_isOk = true;
        if GlobalData:call("shared"):getProperty("scienceInfo"):call("isScienceMapCanFind",self.m_itemId,self.m_value) then
            self.m_isOk = false;
        end
    elseif(self.m_type == 8) then--城堡荣耀
        local buildId = self.m_itemId;
        local starnum = buildId%1000;
        buildId = buildId-starnum;
        local buildDict = LocalController:call("shared"):call("DBXMLManager"):call("getObjectByKey",tostring(buildId));
        local name = buildDict:valueForKey("name"):getCString();
        tmpCellName = getLang(name);
        tmpCellValue = starnum;
        
        tmpCurValue = FunBuildController:call("getInstance"):call("getBuildNumByTypeStarnum",buildId, starnum);
        if(tmpCurValue >= self.m_value) then
            self.m_isOk = true;
        end
        picName = buildDict:valueForKey("pic"):getCString();
        if(GlobalData:call("shared"):getProperty("contryResType")==0) then
            picName = picName..".png";
        else
            picName = picName.."_"..CC_ITOA(GlobalData:call("shared"):getProperty("contryResType"))..".png";
        end
        if (self.m_isShow) then
            picName = "build_icon.png";
        end
        if(not self.m_isOk) then
            self.m_gotoBuildId = FunBuildController:call("getInstance"):call("getMaxStarnumBuildByType",buildId,starnum);
        end
    end
    
    self.m_picNode:removeAllChildren();
    local pic = CCLoadSprite:createSprite(picName);
    if(pic) then
        if (self.m_type == 2 or self.m_type == 6) then
            if(self.m_isShow) then
                CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 60, true);
            else 
                CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 40, true);
            end
        elseif (self.m_type == 5) then
            CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 60, true);
        else 
            CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 40, true);
        end
        self.m_picNode:addChild(pic);
    end
    
    self.m_nameLabel:setColor(cc.c3b(255, 255, 255))
    self.m_valueLabel:setColor(cc.c3b(255, 255, 255))
    
    self.m_nameLabel:setString(tmpCellName);
    if (self.m_type == 2) then
        local tmpBuildName = tmpCellName.." "..getLang("102272", CC_CMDITOA(tmpCellValue));
        self.m_valueLabel:setString("");
        self.m_nameLabel:setString(tmpBuildName);
        self.m_nameLabel:setPositionX(self.m_nameLabel:getPositionX()+0);
    elseif (self.m_type == 6) then
        local tmpBuildName = tmpCellName.." "..getLang("102272", CC_CMDITOA(tmpCellValue));
        self.m_valueLabel:setString("");
        self.m_nameLabel:setString(tmpBuildName);
        self.m_nameLabel:setPositionX(self.m_nameLabel:getPositionX()+0);
    elseif (self.m_type == 3) then
        self.m_tmpName = tmpCellName;
        self.m_nameLabel:setSystemFontSize(16);
        
        if (CCCommonUtilsForLua:isIosAndroidPad()) then
            self.m_nameLabel:setSystemFontSize(40);
            self.m_nameLabel:setDimensions(CCSizeMake(510, 0));
        end
        self.m_nameLabel:setString(self.m_tmpName.." "..CC_SECTOA(self.tmpTime));
        self.m_valueLabel:setString("");
    elseif (self.m_type == 7) then
        self.m_tmpName = tmpCellName;
        self.m_nameLabel:setSystemFontSize(16);
        self.m_nameLabel:setDimensions(CCSizeMake(210, 0));
        if (CCCommonUtilsForLua:isIosAndroidPad()) then
            self.m_nameLabel:setSystemFontSize(40);
            self.m_nameLabel:setDimensions(CCSizeMake(510, 0));
        end
        self.m_nameLabel:setString(self.m_tmpName.." "..CC_SECTOA(self.tmpTime));
        self.m_valueLabel:setString("");
    elseif self.m_type == 0 then
        if self.m_isShow then
            self.m_nameLabel:setString(CC_CMDITOA(tmpSumValue))
            self.m_valueLabel:setString(string.format("/%s",CC_CMDITOA(tmpCellValue)))
            if (not m_isOk) then
                self.m_nameLabel:setColor(cc.c3b(255,0,0))
            end
            self.m_valueLabel:setPositionX(self.m_nameLabel:getPositionX()+self.m_nameLabel:getContentSize().width*self.m_nameLabel:getScaleX())
        else 
            self.m_nameLabel:setString("")
            self.m_valueLabel:setString(string.format("%s",CC_CMDITOA(tmpCellValue)))
            if (not self.m_isOk) then
                self.m_valueLabel:setColor(cc.c3b(255,0,0))
            end
            self.m_valueLabel:setPositionX(self.m_nameLabel:getPositionX())
        end
    elseif (self.m_type == 4) then
        self.m_valueLabel:setString("");
        self.m_nameLabel:setString(string.format("+%s",CC_CMDITOA(tmpCellValue)));
    elseif (self.m_type == 5) then
        self.m_nameLabel:setSystemFontSize(16);
        self.m_nameLabel:setDimensions(CCSizeMake(210, 0));
        if (CCCommonUtilsForLua:isIosAndroidPad()) then
            self.m_nameLabel:setSystemFontSize(40);
            self.m_nameLabel:setDimensions(CCSizeMake(510, 0));
        end
        self.m_valueLabel:setString("");
    elseif(self.m_type == 8) then
        local tmpBuildName = tmpCellName.." "..getLang("160001").." "..CC_CMDITOA(tmpCellValue);
        local tmpValueStr = "";
        self.m_valueLabel:setString(tmpValueStr..CC_ITOA(tmpCurValue).."/"..CC_ITOA(self.m_value));
        if (self.m_value<=1) then
            self.m_valueLabel:setString("");
        end
        self.m_nameLabel:setString(tmpBuildName);
        self.m_nameLabel:setPositionX(self.m_nameLabel:getPositionX()+0);
    else 
        self.m_valueLabel:setString(CC_CMDITOA(tmpCellValue));
        if (self.m_type==1) then
            self.m_valueLabel:setString(CC_CMDITOA(tmpSumValue));
            self.m_value2Label:setString(string.format("/%s",CC_CMDITOA(tmpCellValue)));
            if(CCCommonUtilsForLua:call("isFlip")) then
                self.m_valueLabel:setPositionX(self.m_value2Label:getPositionX());
            else
                self.m_value2Label:setPositionX(self.m_valueLabel:getPositionX()+self.m_valueLabel:getContentSize().width*self.m_valueLabel:getScaleX());
            end
        end
    end
    
    self.m_btn:setVisible(false);
    self.m_btnLabel:setString("");
    if (self.m_isOk) then
        self.m_yesSprite:setVisible(true);
        self.m_noSprite:setVisible(false);
    else 
        self.m_yesSprite:setVisible(false);
        self.m_noSprite:setVisible(true);
        if (self.m_type == 0) then
            self.m_btn:setVisible(true);
            self.m_btnLabel:setString(getLang("102153"));
        elseif (self.m_type == 1) then
            self.m_btn:setVisible(true);
            self.m_btnLabel:setString(getLang("102153"));
        elseif (self.m_type == 2 and self.m_gotoBuildId > 0) then
            self.m_btn:setVisible(true);
            self.m_btnLabel:setString(getLang("103658"));
            if (self.m_isShow) then
                self.m_btn:setVisible(false);
                self.m_btnLabel:setString("");
            end
        elseif (self.m_type == 3) then
            self.m_btn:setVisible(true);
            self.m_btnLabel:setString(getLang("104903"));
        elseif (self.m_type == 7) then
            self.m_btn:setVisible(true);
            self.m_btnLabel:setString(getLang("104903"));
        elseif (self.m_type == 6 and self.m_gotoBuildId > 0) then
            self.m_btn:setVisible(true);
            self.m_btnLabel:setString(getLang("103658"));
            if (self.m_isShow) then
                self.m_btn:setVisible(false);
                self.m_btnLabel:setString("");
            end
        elseif (self.m_type == 8 and self.m_gotoBuildId > 0) then
            self.m_btn:setVisible(true);
            self.m_btnLabel:setString(getLang("103658"));
            if (self.m_isShow) then
                m_btn:setVisible(false);
                self.m_btnLabel:setString("");
            end
        end
        if (CCCommonUtilsForLua:isIosAndroidPad()) then
            local ls = self.m_btnLabel:getScaleX();
            local fw = getContentSize().width;
            if (fw>220) then--防爆框
                self:setScaleX(220/fw * ls);
            end
        else 
            setMaxScaleXByWidth(self.m_btnLabel,100);
        end
        
        if(self.m_type == 1 or self.m_type == 2 or self.m_type == 3 or self.m_type == 5 or self.m_type == 6 or self.m_type == 7 or self.m_type == 8) then
            self.m_nameLabel:setColor(cc.c3b(255,0,0));
            self.m_valueLabel:setColor(cc.c3b(255,0,0));
        end
    end
    if (self.m_type == 4) then
        self.m_yesSprite:setVisible(false);
        self.m_noSprite:setVisible(false);
    end
end

function AllianceMassTeamIFSpeCell:isCellOk( )
    if not self.m_isOk then
        self.m_isOk = false
    end
    MyPrint("isCellOk",self.m_isOk)
    return self.m_isOk
end

function AllianceMassTeamIFSpeCell:setTouchNode( node,  buildId, parentType)
    self.m_touchNode = node;
    self.m_buildId = buildId;
    if not parentType then
        self.m_parentType = 0
    else
        self.m_parentType = parentType;
    end
end

function AllianceMassTeamIFSpeCell:onEnter() 
    -- self:setSwallowsTouches(false);
    -- self:setTouchEnabled(true);
    local function onEnterFrame()
        self:onEnterFrame()
    end
    self.m_entryId = self:getScheduler():scheduleScriptFunc(onEnterFrame, 1.0, false)
    local function rectCallBack(ref)
        self:rectCallBack()
    end   
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(rectCallBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, MSG_BUILD_CELL)

    if (self.tmpNum>0) then
        self:refresh();
    end
    self.tmpNum = self.tmpNum + 1;
end

function AllianceMassTeamIFSpeCell:onExit() 
    -- self:setTouchEnabled(false);
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_BUILD_CELL)
    if self.m_entryId ~= nil then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId=nil
    end
end

function AllianceMassTeamIFSpeCell:onEnterFrame(dt)
    if (self.m_type == 0) then
        local t_isOk = CCCommonUtilsForLua:call("isEnoughResourceByType", self.m_itemId, self.m_value);
        local tmpSumValue = CCCommonUtilsForLua:call("getCurResourceByType",self.m_itemId)
        if (self.m_isShow) then
            self.m_nameLabel:setString(CC_CMDITOA(tmpSumValue));
            if (not t_isOk) then
                self.m_nameLabel:setColor(cc.c3b(255,0,0));
            else 
                self.m_nameLabel:setColor(cc.c3b(255,255,255));
            end
            self.m_valueLabel:setPositionX(self.m_nameLabel:getPositionX()+self.m_nameLabel:getContentSize().width*self.m_nameLabel:getOriginScaleX());
        else 
            self.m_nameLabel:setString("");
            if (not t_isOk) then
                self.m_valueLabel:setColor(cc.c3b(255,0,0));
            else 
                self.m_valueLabel:setColor(cc.c3b(255,255,255));
            end
            self.m_valueLabel:setPositionX(self.m_nameLabel:getPositionX());
        end
        if (self.m_isOk or t_isOk) then
            CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_BUILD_UPGRADE)
        end
        self.m_isOk = t_isOk;
    end
    
    if(self.m_type == 3) then
        self.tmpTime = self.tmpTime - 1;
        self.m_nameLabel:setString(self.m_tmpName.." "..CC_SECTOA(self.tmpTime));
        if (self.tmpTime<=0) then
            self:removeFromParent();
        end
    end
    if(self.m_type == 7) then
        self.tmpTime = self.tmpTime - 1;
        self.m_nameLabel:setString(self.m_tmpName.." "..CC_SECTOA(self.tmpTime));
        if (self.tmpTime<=0) then
            self:removeFromParent();
        end
    end
end

function AllianceMassTeamIFSpeCell:onTouchBegan(x,y)
    if (self.m_btn:isVisible() and (self.m_type==0 or self.m_type==1 or self.m_type==2 or self.m_type==3 or self.m_type == 6 or self.m_type == 7 or self.m_type == 8) and self.m_touchNode and isTouchInside(self.m_touchNode,x,y) and isTouchInside(self.m_touchBtn,x,y)) then
        self.m_btn:setScale(1.1);
        SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
        return true;
    end
    return false;
end

function AllianceMassTeamIFSpeCell:onTouchMoved(x,y)
    self.m_btn:setScale(1.0);
end

function AllianceMassTeamIFSpeCell:onTouchEnded(x,y)
    self.m_btn:setScale(1.0)
    if self.m_type == 1 then
        CCSafeNotificationCenter:postNotification("msg.rally.close")
        -- 通过礼包购买
        if self.m_getByGift then
            local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tostring(self.m_itemId))
            PopupViewController:call("addPopupView", view)
        else
            Dprint("AllianceM", self.m_itemId, self.m_value)
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("BatchBuyItemView"), "name")
            dict:setObject(CCString:create(tostring(self.m_itemId)), "itemId")
            dict:setObject(CCString:create(tostring(self.m_value)), "value")
            LuaController:call("openPopViewInLua", dict)
        end
    elseif (self.m_type == 2 and self.m_gotoBuildId>0) then
        local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE);
        if(self.m_gotoBuildId == SPE_BUILD_QIJI)then
            local scene = ImperialScene:call("getInstance")
            if (layer) then
                scene:call("onMoveToSpeBuildAndPlay", self.m_gotoBuildId, true);
                PopupViewController:call("removeAllPopupView")
            end
            return;
        end
        if (layer) then
            scene:call("onMoveToBuildAndPlay", self.m_gotoBuildId, true);
            PopupViewController:call("removeAllPopupView")
        end
    elseif (self.m_type == 6 and self.m_gotoBuildId>0) then
    elseif (self.m_type == 3) then
        if (self.m_parentType==0) then
            local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_BUILDING);
            local tmpTime = QueueController:call("getQueueInfoByQid", qid):getProperty("finishTime") - LuaController:call("getWorldTime")
            local function spdCallBack()
                self:spdCallBack()
            end
            YesNoDialog:showTime( getLang("102120") , spdCallBack, tmpTime, getLang("104903"));
        elseif (self.m_parentType==1) then
            local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_SCIENCE);
            local tmpTime = QueueController:call("getQueueInfoByQid", qid ):getProperty("finishTime") - LuaController:call("getWorldTime")
            local function spdCallBack()
                self:spdCallBack()
            end
            YesNoDialog:showTime( getLang("121986") , spdCallBack, tmpTime, getLang("104903"),false);
        end
    elseif (self.m_type == 7) then
        local qType = QueueController:call("getQueueInfoByQid", self.m_value):getProperty("type");
        if (qType == QueueType.TYPE_DRAGON_BUILD) then
            local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_DRAGON_BUILD);
            local tmpTime = QueueController:call("getQueueInfoByQid", qid):getProperty("finishTime") - LuaController:call("getWorldTime")
            YesNoDialog:showTime( getLang("102120") , nil, tmpTime, getLang("104903"));
        end
    elseif (self.m_type == 8 and self.m_gotoBuildId>0) then
        local scene = ImperialScene:call("getInstance")
        local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE);
        if (layer and scene) then
            scene:call("onMoveToBuildAndPlay", self.m_gotoBuildId, true);
            PopupViewController:call("removeAllPopupView")
        end
    else 
        if(self.m_buildId ~=0)then
            if (self.m_parentType == 0) then
                local lua_path = "game.CommonPopup.UseResToolView"
                package.loaded[lua_path] = nil
                require(lua_path)
                PopupViewController:addPopupView(UseResToolView:create(self.m_itemId))
            elseif (self.m_parentType == 1) then
                CCSafeNotificationCenter:call("postNotification", MSG_SCIENCE_CLOSE)
                local lua_path = "game.CommonPopup.UseResToolView"
                package.loaded[lua_path] = nil
                require(lua_path)
                PopupViewController:addPopupView(UseResToolView:create(self.m_itemId))
                
            end
        else
            local lua_path = "game.CommonPopup.UseResToolView"
            package.loaded[lua_path] = nil
            require(lua_path)
            PopupViewController:addPopupView(UseResToolView:create(self.m_itemId))
        end
    end
end

function AllianceMassTeamIFSpeCell:spdCallBack()
    if (self.m_parentType == 0) then
        local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_BUILDING);
        local key = QueueController:call("getQueueInfoByQid", qid):getProperty("key");
        local tmpTime = QueueController:call("getQueueInfoByQid",qid):getProperty("finishTime") - LuaController:call("getWorldTime")
        local gold = CCCommonUtilsForLua:call("getGoldByTime",tmpTime);
        if (tmpTime<=GlobalData:call("shared"):getProperty("freeSpdT")) then
            gold = 0;
        end
        if(FunBuildController:call("getInstance"):call("costCD",tonumber(key), "", gold)) then
            self:removeFromParent();
        end
    elseif (self.m_parentType == 1) then
        local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_SCIENCE);
        local key = QueueController:call("getQueueInfoByQid",qid ):getProperty("key");
        local tmpTime = QueueController:call("getQueueInfoByQid",qid ):getProperty("finishTime") - LuaController:call("getWorldTime")
        local gold = CCCommonUtilsForLua:call("getGoldByTime",tmpTime);
        if( gold <= GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold") )then
            QueueController:call("startCCDQueue", qid, "", false, gold,"",1);
            self:removeFromParent();
        else
            YesNoDialog:call("gotoPayTips")
        end
    end
end

function AllianceMassTeamIFSpeCell:rectCallBack(obj)
    if(self.m_type==3 or self.m_type == 7) then
        self.m_rectPic:setVisible(true);
        local fadeout = cc.FadeOut:create(0.4);
        local fadein = cc.FadeOut:create(0.4);
        local seq = cc.Sequence:create(fadein, fadeout, nil);
        self.m_rectPic:runAction(cc.Repeat:create(seq, 2));
    end
end

return AllianceMassTeamIFSpeCell