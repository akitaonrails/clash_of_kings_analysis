UpStarView = class("UpStarView",
    function()
        return ArcPopupBaseView:call("create")
    end
)
UpStarView.__index = UpStarView

local CC_SECTOA = format_time
local ALLTIME = 4
local BUILD_RONGYAO_CASR_EFF = 751 --升级建筑，荣耀徽记减少 个数
local LUCKDAY_EFFECT_4_VALUE = 454
local QID_MAX = 32767
local FUN_BUILD_WALL = 419000
local FUN_BUILD_MAIN = 400000
-- 当激活一个新的luck的时候，会触发此消息
local LUCKDAY_NOTIFY = "LuckdayActivityNotify"
local LUCKDAY_EFFECT_NOTIFY = "LuckdayActivityEffectNotify"
local Music_Sfx_city_build = "city_build" --点击后执行造建筑操作，建筑升级同这个声效，有建筑锤子的声音
local FUN_BUILD_NORMAL = 0
local  MSG_MAINSCENCE_GOBACK = "msg_main_scence_goback"
local BUILD_QUEUE_2ND = 1102
local LEVEL_SCENE = 0
local MSG_BUILD_CELL = "msg_build_cell"
local FUN_BUILD_STONE =  412000
local FUN_BUILD_WOOD = 413000
local FUN_BUILD_IRON = 414000
local FUN_BUILD_FOOD = 415000
local FUN_BUILD_QIJI = 422000
local FUN_BUILD_CELLAR = 404000
local FUN_BUILD_BARRACK1 = 423000
local FUN_BUILD_BARRACK2 = 424000
local FUN_BUILD_BARRACK3 = 425000
local FUN_BUILD_BARRACK4 = 426000
local FUN_BUILD_BARRACK = 410000
local FUN_BUILD_HOSPITAL = 411000
local FUN_BUILD_TRAINFIELD = 427000
local FUN_BUILD_FORGE = 429000
local FUN_BUILD_ARROW_TOWER = 418000
local FUN_BUILD_TAVERN =  401000
local FUN_BUILD_SMITHY = 407000
local FUN_BUILD_STABLE = 402000
local FUN_BUILD_SACRIFICE = 428000
local FUN_BUILD_SCIENE = 403000
local FUN_BUILD_HIGHTECH = 436000 -- 高级科技建筑
local FUN_BUILD_WATCH_TOWER = 417000
local SPE_BUILD_QIJI = 9990015
local FUN_BUILD_UPING = 4
local FUN_BUILD_CREATE = 3
local  MSG_REFREASH_BUILD_UPGRADE = "msg_refreash_build_upgrade"
local  MSG_SCIENCE_CLOSE = "_science_close"
local RES_SCIENCE_VIEW = "ResScienceUpView"
local RES_BUILD_CREATE_VIEW = "ResBuildCreateView"
local RES_BUILD_UP_VIEW = "ResBuildUpView"
local RES_SCIENCE_VIEW = "ResScienceUpView"


-------------------------------------------- UpStarCell Begin --------------------------------------------

local UpStarCell = class("UpStarCell", function()
    return cc.Layer:create()
end)

function UpStarCell:create(type, itemId, value, isShow,initPrice)
    local ret = UpStarCell.new()
    if ret:init(type, itemId, value, isShow,initPrice) == false then
        return nil
    end
    return ret
end

function UpStarCell:init(type, itemId, value, isShow,initPrice)
    --初始化界面
    MyPrint("UpStarCell init start")
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/ResUpCell02ForLua.ccbi"
    local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    self.m_bIsPad = m_bIsPad
    if self.m_bIsPad then
        ccbiURL = "hdccbi/ResUpCell02ForLua.ccbi"
    end
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("UpStarCell loadccb error")
        return nil
    end
    self:setContentSize(nodeccb:getContentSize())
    self:addChild(nodeccb)
    --事件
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

    self.m_type = type;
    self.m_itemId = itemId;
    self.m_value = value;
    self.tmpNum = 0;
    if isShow then
        self.m_isShow = isShow;
    else
        self.m_isShow = false
    end
    if initPrice then
        self.m_initPrice = initPrice;
    else
        self.m_initPrice = 0
    end
    self.m_isOk = true
    self.m_buildId = 0
    self.m_gotoBuildId = 0
    self.m_parentType = 0
    self.m_createInfo = ""
    self.tmpNum = 0
    self.tmpTime = 0
    self.m_tmpName = ""
    self:refresh();
    return true
end

function UpStarCell:refresh()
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
    elseif (self.m_type == 0) then

        local curCellValue = tmpCellValue;
        if (self.m_initPrice > 0) then
            -- 幸运日特殊处理
            curCellValue = self.m_initPrice;
        end

        if(self.m_isShow) then
            self.m_nameLabel:setString(CC_CMDITOA(tmpSumValue));
            self.m_valueLabel:setString(string.format("/%s",CC_CMDITOA(curCellValue)));
            if (not m_isOk) then
                self.m_nameLabel:setColor(cc.c3b(255,0,0))
            end
            self.m_valueLabel:setPositionX(self.m_nameLabel:getPositionX()+self.m_nameLabel:getContentSize().width*self.m_nameLabel:getScaleX());
        else 
            self.m_nameLabel:setString("");
            self.m_valueLabel:setString(string.format("%s",CC_CMDITOA(curCellValue)));
            if (not self.m_isOk) then
                self.m_valueLabel:setColor(cc.c3b(255,0,0))
            end
            self.m_valueLabel:setPositionX(self.m_nameLabel:getPositionX());
        end

        if (self.m_initPrice > 0) then
            setLabelReduce(self.m_valueLabel, 2, CC_CMDITOA(tmpCellValue), self.m_isOk)
            if (self.m_isOk) then
                local tmp = tonumber(tmpCellValue) / tonumber(curCellValue) * 100;
                tmp = math.floor(tmp + 0.1);
                local resReduce = 100- tmp;
                local str = "-";
                str = str..CC_ITOA(resReduce);
                str = str.."%";
                self.m_reduceTxt:setString(str);
            end
        else
            setLabelReduce(self.m_valueLabel, 0,"",true)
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

function UpStarCell:isCellOk( )
    if not self.m_isOk then
        self.m_isOk = false
    end
    MyPrint("isCellOk",self.m_isOk)
    return self.m_isOk
end

function UpStarCell:setTouchNode( node,  buildId, parentType)
    self.m_touchNode = node;
    self.m_buildId = buildId;
    if not parentType then
        self.m_parentType = 0
    else
        self.m_parentType = parentType;
    end
end

function UpStarCell:onEnter() 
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

function UpStarCell:onExit() 
    -- self:setTouchEnabled(false);
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_BUILD_CELL)
    if self.m_entryId ~= nil then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId=nil
    end
end

function UpStarCell:onEnterFrame(dt)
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

function UpStarCell:onTouchBegan(x,y)
    if (self.m_btn:isVisible() and (self.m_type==0 or self.m_type==1 or self.m_type==2 or self.m_type==3 or self.m_type == 6 or self.m_type == 7 or self.m_type == 8) and self.m_touchNode and isTouchInside(self.m_touchNode,x,y) and isTouchInside(self.m_touchBtn,x,y)) then
        self.m_btn:setScale(1.1);
        SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
        return true;
    end
    return false;
end

function UpStarCell:onTouchMoved(x,y)
    self.m_btn:setScale(1.0);
end

function UpStarCell:onTouchEnded(x,y)
    self.m_btn:setScale(1.0);
    if (self.m_type == 1) then
        if self.m_itemId == 200065 and CCCommonUtilsForLua:isFunOpenByKey("sale_badge") then
            local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tostring(self.m_itemId))
            PopupViewController:call("addPopupView", view)
        else
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("BatchBuyItemView"), "name")
            dict:setObject(CCString:create(self.m_itemId), "itemId")
            dict:setObject(CCString:create(self.m_value), "value")
            LuaController:call("openPopViewInLua", dict)
        end
    elseif (self.m_type == 2 and self.m_gotoBuildId>0) then
        local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE);
        if(self.m_gotoBuildId == SPE_BUILD_QIJI)then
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


function UpStarCell:spdCallBack()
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

function UpStarCell:rectCallBack(obj)
    if(self.m_type==3 or self.m_type == 7) then
        self.m_rectPic:setVisible(true);
        local fadeout = cc.FadeOut:create(0.4);
        local fadein = cc.FadeOut:create(0.4);
        local seq = cc.Sequence:create(fadein, fadeout, nil);
        self.m_rectPic:runAction(cc.Repeat:create(seq, 2));
    end
end

-------------------------------------------- UpStarCell End --------------------------------------------


-------------------------------------------- UpStarView begin --------------------------------------------

function UpStarView:create(dict)
    local view = UpStarView.new()
    if view:initView(dict["itemId"]) == false then
        return false
    end

    PopupViewController:addPopupInView(view, false)
    return true
end

function UpStarView:onEnter(  )
    UIComponent:call("getInstance"):call("showResourceBar",true)
    if (self.m_openNum>0) then
        self:updateInfo(NULL);
    end
    if (self.m_pos <= 0) then
        local function onRefresh(ref)
            self:updateInfo()
        end   
        local t = tolua.cast(self, "cc.Node")
        local handler = t:registerHandler(onRefresh)
        CCSafeNotificationCenter:registerScriptObserver(self, handler, LUCKDAY_EFFECT_NOTIFY)
        local function updateLuckydayLbl()
            self:updateLuckydayLbl()
        end
        self.m_entryId = self:getScheduler():scheduleScriptFunc(updateLuckydayLbl, 1.0, false)
    end
    self.m_openNum = self.m_openNum + 1;
    local function onRefresh(ref)
        self:updateInfo()
    end   
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, MSG_REFREASH_BUILD_UPGRADE)
end
function UpStarView:onExit(  )
    UIComponent:call("getInstance"):call("showResourceBar",false)
    CCSafeNotificationCenter:unregisterScriptObserver(self, LUCKDAY_EFFECT_NOTIFY)
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_REFREASH_BUILD_UPGRADE)
    if self.m_entryId ~= nil then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId=nil
    end
end
function UpStarView:initView(itemId)
    if self:call("init",6) == false then
        -- print("UpStarView init error")
        return false    
    end
    self:call("setIsLua", true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 510, true)
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/UpstarViewForLua.ccbi"
    if self.m_bIsPad then
        ccbiURL = "hdccbi/UpstarViewForLua.ccbi"
    end    
    self.nodeccb = CCBReaderLoad(ccbiURL,proxy,self)
    if self.nodeccb == nil then
        -- print("UpStarView loadccb error")
        return false
    end
    self:addChild(self.nodeccb)
    self:setContentSize(self.nodeccb:getContentSize())
    local addHeight = self:call("getExtendHeight")
    self.m_isReturn = true;
    if not itemId then
        self.m_buildId = 0
    else
        self.m_buildId = itemId;
    end
    self.m_pos = 0;
    self._tmpGold = 0
    self._resGold = 0
    self._tmpTime = 0
    self.m_openNum = 0
    self.m_qid = QID_MAX
    self.m_rentTime = 0
    self.m_progresscnt_2 = 0
    self.m_progresscnt = 0
    self.StarRateCur = 0
    self.m_isStarToolOK = true
    self.willUnlockItems = {}
    self.m_inBtnGoldNum:setString("1");
    self.m_demandLabel:setString(getLang("102130"));
    self.m_scrollView = CCScrollView:create(self.m_infoList:getContentSize());
    self.m_scrollView:setDirection(kCCScrollViewDirectionVertical);
    self.m_infoList:addChild(self.m_scrollView);
    self:updateInfo(nil);
    self.m_openNum=0;
    self.m_upBtnMsgLabel:setString(getLang("102104"));
    self.m_btnMsgLabel:setString(getLang("102127"));
    self:getRGBAProtocols()
    self.m_arrowNode:setVisible(false);
    local m_info = FunBuildController:call("getFunbuildForLua", self.m_buildId);--进度条显示
    self.StarRateCur = math.floor(m_info:getProperty("starRate"));
    local delayS = function()
        self:BrownProgressShow()
    end
    performWithDelay(self,delayS,0)--进度的延时效果显示
    local delayS2 = function()
        self:YellowProgressShow()
    end
    performWithDelay(self,delayS2,0.4)--进度的延时效果显示
    self:TextReloc();--进度显示的定位
    self:FameShow();--定位荣誉勋章
    self:starUpInfo();--添加文本及数据信息
    self:helpLoc(); --help的自适应位置确定

    local winSize = cc.Director:getInstance():getIFWinSize()
    self.m_luckyDayLabel = cc.Label:create()
    self.m_luckyDayLabel:setVisible(false);
    self.m_luckyDayLabel:setAnchorPoint(ccp(0.5, 1));
    self.m_luckyDayLabel:setColor(cc.c3b(187, 0, 0))
    if not CCCommonUtilsForLua:isIosAndroidPad() then
        self.m_luckyDayLabel:setPosition(ccp(winSize.width*0.5, winSize.height - 90));
        self.m_luckyDayLabel:setSystemFontSize(22);
        self.m_luckyDayLabel:setDimensions(winSize.width - 50, 0);
    else
        self.m_luckyDayLabel:setPosition(ccp(winSize.width*0.5, winSize.height - 160));
        self.m_luckyDayLabel:setSystemFontSize(40)
        self.m_luckyDayLabel:setDimensions(winSize.width - 100, 0);
    end
    self.nodeccb:addChild(self.m_luckyDayLabel);

    MyPrint("UpStarView: addHeight is "..tostring(addHeight))
    --事件
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.nodeccb:registerScriptHandler(onNodeEvent)
    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)
        
        -- print("UpStarView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end
    return true
end

function UpStarView:onTouchBegan(x, y)
    return true
end

function UpStarView:onTouchMoved(x, y)
end

function UpStarView:onTouchEnded(x, y)
end

function UpStarView:getRGBAProtocols(  )
    local tmpVec = self.m_mainNode:getChildren()
    for i = 1,#tmpVec do
        local fadeIn = cc.FadeIn:create(0.5);
        tmpVec[i]:runAction(fadeIn)
    end
end
function UpStarView:updateInfo(  )
    local isCanUp = true;
    local name = "";
    local silver_need = 0;
    local wood_need = 0;
    local time_need = 0;
    local stone_need = 0;
    local food_need = 0;
    local iron_need = 0;
    local tool_need = "";
    local building = "";
    local destip = "";
    local star_building = "";
    local level = 0;
    local star_num = 0;
    local star_rate = 0;
    self.m_buildType = -1;
    local buildUuid = "";
    if self.m_pos>0 then
        local dictInfo = LocalController:call("shared"):call("DBXMLManager"):call("getObjectByKey",tostring(self.m_buildId));
        name = dictInfo:valueForKey("name"):getCString();
        silver_need = dictInfo:valueForKey("silver"):intValue();
        wood_need = dictInfo:valueForKey("wood"):intValue();
        time_need = dictInfo:valueForKey("time"):intValue();
        stone_need = dictInfo:valueForKey("stone"):intValue();
        food_need = dictInfo:valueForKey("food"):intValue();
        iron_need = dictInfo:valueForKey("iron"):intValue();
        tool_need = dictInfo:valueForKey("item"):getCString();
        building = dictInfo:valueForKey("building"):getCString();
        destip = dictInfo:valueForKey("starDescription"):getCString();
        star_num = dictInfo:valueForKey("starNum"):intValue();
        star_rate = dictInfo:valueForKey("starRate"):floatValue();
        star_building = dictInfo:valueForKey("star_building"):getCString();
        if dictInfo:objectForKey("star_building_new") then
            local tmpB = dictInfo:valueForKey("star_building_new"):getCString();
            if tmpB ~= "" then
                star_building = tmpB;
            end
        end
    else 
        local m_info = FunBuildController:call("getFunbuildForLua", self.m_buildId);
        name = m_info:getProperty("name");
        silver_need = m_info:getProperty("silver_need");
        wood_need = m_info:getProperty("wood_need");
        time_need = m_info:getProperty("time_need");
        stone_need = m_info:getProperty("stone_need");
        food_need = m_info:getProperty("food_need");
        iron_need = m_info:getProperty("iron_need");
        tool_need = m_info:getProperty("tool_need");
        building = m_info:getProperty("building");
        star_building = m_info:getProperty("star_building");        
        level = m_info:getProperty("level");
        destip = m_info:getProperty("tip");
        star_num = m_info:getProperty("starNum");
        star_rate  = m_info:getProperty("starRate");
        self.m_buildType = m_info:getProperty("type");
        buildUuid = m_info:getProperty("uuid");
    end

    self._tmpTime = time_need;
    self.m_nameLabel:setString(getLang(name));
    local strtemp = tostring(star_num);
    self.m_StarNum:setString(strtemp);--当前星个数
    strtemp = tostring(star_num+1);
    self.m_StarNum1:setString(strtemp);--下一个星个数
    
    if self.m_pos>0 then
        if CCCommonUtilsForLua:isIosAndroidPad() then
            self.m_nameLabel:setPositionY(self.m_nameLabel:getPositionY() + 19.4);  --名称
        else
            self.m_nameLabel:setPositionY(self.m_nameLabel:getPositionY()+10);
        end
    end
    stone_need = FunBuildController:call("getInstance"):call("getBuildFinalResCost",stone_need, self.m_buildType, level, star_num, WorldResourceType.Stone);
    iron_need = FunBuildController:call("getInstance"):call("getBuildFinalResCost",iron_need, m_buildType, level, star_num, WorldResourceType.Iron);
    food_need = FunBuildController:call("getInstance"):call("getBuildFinalResCost",food_need, m_buildType, level, star_num, WorldResourceType.Food );
    wood_need = FunBuildController:call("getInstance"):call("getBuildFinalResCost",wood_need, m_buildType, level, star_num, WorldResourceType.Wood );

    if self.m_pos > 0 then
        self._tmpTime = time_need / (1+(CCCommonUtilsForLua:call("getEffectValueByNum",68,true,buildUuid)+CCCommonUtilsForLua:call("getEffectValueByNum",302))*1.0/100);
    else
        --773  荣耀建筑，升级绝对时间减少（单位：秒）        --10 0
        local temp1 = 1 + (CCCommonUtilsForLua:call("getEffectValueByNum",68,true,buildUuid) + CCCommonUtilsForLua:call("getEffectValueByNum",302)) * 1.0 / 100
        local temp2 = CCCommonUtilsForLua:call("getEffectValueByNum",773)*3600;
        self._tmpTime = time_need / temp1  - temp2
        self._tmpTime = math.max(3, self._tmpTime);
    end
    self._tmpGold = CCCommonUtilsForLua:call("getGoldByTime",math.floor(self._tmpTime));
    self._resGold = 0;
    local timeInfo = CC_SECTOA(self._tmpTime);   --所需时间
    self.m_timeLabel:setString(timeInfo);
    
    local _itemH = 46;
    local curY = 25;
    local curX = 30;
    
    if CCCommonUtilsForLua:isIosAndroidPad() then
        _itemH = 46;
        curX = 25;
        curY = 30;
    end
    self.m_instantBtn:setEnabled(true);
    self.m_scrollView:getContainer():removeAllChildren();

    self.m_lfood = 0;
    self.m_lwood = 0;
    self.m_liron = 0;
    self.m_lstone = 0;
    self.curY = curY

    local luckydayReduce = 0;
    if self.m_pos <= 0 then
        luckydayReduce = CCCommonUtilsForLua:call("getEffectValueByNum",LUCKDAY_EFFECT_4_VALUE)/100;
    end

    self:createOneInfoCell(WorldResourceType.Stone, stone_need, GlobalData:call("shared"):getProperty("resourceInfo"):call("totalStone"), curX, self.curY, _itemH, self.m_lstone, luckydayReduce);
    self:createOneInfoCell(WorldResourceType.Iron, iron_need, GlobalData:call("shared"):getProperty("resourceInfo"):call("totalIron"), curX, self.curY, _itemH, self.m_liron, luckydayReduce);
    self:createOneInfoCell(WorldResourceType.Food, food_need, GlobalData:call("shared"):getProperty("resourceInfo"):call("totalFood"), curX, self.curY, _itemH, self.m_lfood, luckydayReduce);
    self:createOneInfoCell(WorldResourceType.Wood, wood_need, GlobalData:call("shared"):getProperty("resourceInfo"):call("totalWood"), curX, self.curY, _itemH, self.m_lwood, luckydayReduce);
    
    if tool_need ~= "" then
        local toolItems = CCCommonUtilsForLua:splitString(tool_need, "|");
        for i=1,#toolItems do
            local curTool = toolItems[i];
            local item = CCCommonUtilsForLua:splitString(curTool, ";");
            
            local id = tonumber(item[1]);
            local num = tonumber(item[2]);
            if (id == 200065) then --荣耀徽记id
                num = num - CCCommonUtilsForLua:call("getEffectValueByNum",BUILD_RONGYAO_CASR_EFF);
                num = math.max(num, 0);
            end
            
            local itemTool = UpStarCell:create(1, id, num);
            if(CCCommonUtilsForLua:isIosAndroidPad())then
                itemTool:setScale(0.4);
            end
            itemTool:setPosition(ccp(curX, self.curY));
            itemTool:setTouchNode(self.m_infoList,self.m_buildId);
            self.m_scrollView:addChild(itemTool);
            self.curY = _itemH + self.curY;
            
            if (not itemTool:isCellOk()) then
                local toolInfo = ToolController:call("getToolInfoByIdForLua", id);
                self._resGold = self._resGold + (num - toolInfo:call("getCNT")) * toolInfo:getProperty("price");
                if(toolInfo:call("getCNT") - num >= 0 and id == 200065) then
                    self.m_isStarToolOK = true;
                else
                    self.m_isStarToolOK = false;
                end
            end
        end
    end
    
    self._tmpGold = self._tmpGold + self._resGold;
    self.m_inBtnGoldNum:setString(tostring(self._tmpGold));
    setLabelReduce(self.m_inBtnGoldNum, 1, CC_ITOA(self._tmpGold), true)

    if (building~="") then        
        local buildItems = CCCommonUtilsForLua:splitString(building, "|");
        for i=1,#buildItems do
            local curBuild = buildItems[i];
            local tmpbuildVec = CCCommonUtilsForLua:splitString(curBuild, ";");
            local paramBuild = tonumber(tmpbuildVec[1])+tonumber(tmpbuildVec[2]);
            local itemBuild = UpStarCell:create(2, paramBuild, 0);
            if(CCCommonUtilsForLua:isIosAndroidPad()) then
                itemBuild:setScale(0.4);
            end
            itemBuild:setPosition(ccp(curX, self.curY));
            itemBuild:setTouchNode(self.m_infoList,self.m_buildId);
            self.m_scrollView:addChild(itemBuild);
            self.curY = _itemH + self.curY;
            
            if (not itemBuild:isCellOk()) then
                isCanUp = false;
                self.m_instantBtn:setEnabled(false);
            end
        end
    end
    
    if (star_building~="") then
        local buildItems = CCCommonUtilsForLua:splitString(star_building, ";");
        for i=1,#buildItems do
            local curBuild = buildItems[i];
            local cellVec = CCCommonUtilsForLua:splitString(curBuild, ",");
            
            if (#cellVec>=2) then
                local paramBuild = tonumber(cellVec[1]);--要求建筑的id及等级
                local BuildNum = tonumber(cellVec[2]);--要求建筑的个数
                local itemBuild = UpStarCell:create(8, paramBuild, BuildNum);
                if(CCCommonUtilsForLua:isIosAndroidPad()) then
                    itemBuild:setScale(0.4);
                end
                itemBuild:setPosition(ccp(curX, self.curY));
                itemBuild:setTouchNode(self.m_infoList,self.m_buildId);
                self.m_scrollView:addChild(itemBuild);
                self.curY = _itemH + self.curY;
                if (not itemBuild:isCellOk()) then
                    isCanUp = false;
                    self.m_instantBtn:setEnabled(false);
                end
            end
        end
    end
    
    --没有队列，显示条件不足
    local qid = QueueController:call("getInstance"):call("canMakeItemByType",QueueType.TYPE_BUILDING, 1);--_tmpTime, 取空闲队列，并不判断有效期是否够用
    if(QID_MAX == qid) then
        local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_BUILDING)
        local itemQueue = UpStarCell:create(3, WorldResourceType.Food, qid);
        if(CCCommonUtilsForLua:isIosAndroidPad()) then
            itemQueue:setScale(0.4);
        end
        itemQueue:setPosition(ccp(curX, self.curY));
        itemQueue:setTouchNode(self.m_infoList,self.m_buildId);
        self.m_scrollView:addChild(itemQueue);
        self.curY = _itemH + self.curY;
        self.m_qid = qid;
    else 
        self.m_qid = qid;
    end
    self.m_upBtn:setEnabled(isCanUp);
    self.curY = self.curY - 23;
    self.m_scrollView:setContentSize(CCSize(self.m_infoList:getContentSize().width,self.curY));
    self.m_scrollView:setContentOffset(ccp(0, self.m_infoList:getContentSize().height - self.curY));
    local touchable = true;
    if self.curY < self.m_infoList:getContentSize().height then
        touchable = false
    end
    self.m_scrollView:setTouchEnabled(touchable);
    if (CCCommonUtilsForLua:isFunOpenByKey("sale_badge")) then
        if (not self.m_isStarToolOK) then
            self.m_upBtn:setEnabled(false);
            self.m_instantBtn:setEnabled(false);
        end
    end
    
end

function UpStarView:TextReloc(  )
    if self.StarRateCur == 0 then
        self.m_lvLabel:setPosition(cc.p(22.7,196.6))
    elseif self.StarRateCur == 10 then
        self.m_lvLabel:setPosition(cc.p(64.7,209.6))
    elseif self.StarRateCur == 20 then
        self.m_lvLabel:setPosition(cc.p(105.7,212.6))
    elseif self.StarRateCur == 30 then
        self.m_lvLabel:setPosition(cc.p(151.7,203.6))
    elseif self.StarRateCur == 40 then
        self.m_lvLabel:setPosition(cc.p(192.7,181.6))
    elseif self.StarRateCur == 50 then
        self.m_lvLabel:setPosition(cc.p(228.7,156.6))
    elseif self.StarRateCur == 60 then
        self.m_lvLabel:setPosition(cc.p(249.7,125.6))
    elseif self.StarRateCur == 70 then
        self.m_lvLabel:setPosition(cc.p(261.7,90.6))
    elseif self.StarRateCur == 80 then
        self.m_lvLabel:setPosition(cc.p(253.7,52.6))
    elseif self.StarRateCur == 90 then
        self.m_lvLabel:setPosition(cc.p(236.7,18.6))
    elseif self.StarRateCur == 100 then
        self.m_lvLabel:setPosition(cc.p(211.7,-15.4))
    else
        self.m_lvLabel:setPosition(cc.p(-100,-100))
    end
    
    local strtemp = tostring(self.StarRateCur);
    strtemp = strtemp.."%";
    self.m_lvLabel:setString(strtemp);
    
end

function UpStarView:FameShow(  )
    local fame = CCLoadSprite:createSprite("rongyuxunzhang_hui.png");
    fame:setPosition(ccp(243.9,-37.2));
    self.m_prograssShowNode:addChild(fame,10);    
end

function UpStarView:starUpInfo( )
    local function getAddStr( curPara, nextPara, isPersent, isAdd)
        local ret = "";
        if (isAdd) then
            ret = "+";
        end
        local add1 = tonumber(nextPara) - tonumber(curPara);
        ret = ret..tostring(add1);
        if (isPersent) then
            ret = ret.."%";
        end
        return ret;
    end  
    self.m_para1Node:setVisible(false);
    self.m_para2Node:setVisible(false);
    self.m_para3Node:setVisible(false);
    self.m_para4Node:setVisible(false);
    local tmpCnt = 0;
    local m_info = FunBuildController:call("getFunbuildForLua", self.m_buildId);
    local strstr = tostring(m_info:getProperty("starNum"));
    self.m_StarNum:setString(strstr); --当前星个数
    strstr = tostring(m_info:getProperty("starNum")+1);
    self.m_StarNum1:setString(strstr); --下一个星个数
    self.m_proText:setString(getLang("160022")); --160022="进度:"
    MyPrint("cjy starRate",m_info:getProperty("starRate"))
    local strtemp = math.floor(m_info:getProperty("starRate"));
    strtemp = strtemp.."%";
    self.m_curpro:setString(strtemp);
    self.m_inc1:setString("+10%");
    self.m_inc1:setColor(cc.c3b(0, 255, 0));
    if(tonumber(m_info:getProperty("starRate")) >= 90) then
        self.m_proText:setString(getLang("102176"));
        self.m_proText:setSystemFontSize(15);
        self.m_curpro:setString(getLang("160001"));
        self.m_curpro:setSystemFontSize(15);
        self.m_inc1:setString(CC_ITOA(m_info:getProperty("starNum")+1));
        self.m_inc1:setSystemFontSize(15);
    end
    if (m_info:getProperty("type")==FUN_BUILD_WOOD or m_info:getProperty("type")==FUN_BUILD_STONE or m_info:getProperty("type")==FUN_BUILD_IRON or m_info:getProperty("type")==FUN_BUILD_FOOD) then
        self.m_onetext:setString(getLang("102122")); --每小时产量
        self.m_oneleft:setString(CC_ITOA(m_info:getProperty("para1")));
        self.m_twotext:setString(getLang("108543")); --容量
        self.m_twoleft:setString(CC_ITOA(m_info:getProperty("para2")));
        tmpCnt = 2;
        local nextParas = m_info:getProperty("nextLevelParas");
        local nextVec = CCCommonUtilsForLua:splitString(nextParas, ",");
        if (#nextVec>=2) then
            local str = "+";
            str = str..(CC_ITOA(atoi(nextVec[1]) - m_info:getProperty("para1")));
            self.m_oneright:setString(str);
            str = "+";
            str = str..(CC_ITOA(atoi(nextVec[2]) - m_info:getProperty("para2")));
            self.m_tworight:setString(str);
        end
        self.m_para1Node:setVisible(true);
        self.m_para2Node:setVisible(true);
    elseif(m_info:getProperty("type") == FUN_BUILD_QIJI or m_info:getProperty("type") == FUN_BUILD_MAIN) then
        self.m_desToStar:setString(getLang(m_info:getProperty("starDescription")));
        if(CCCommonUtilsForLua:isIosAndroidPad()) then
            self.m_desToStar:setSystemFontSize(18);
        else
            self.m_desToStar:setSystemFontSize(22);
        end
    elseif(m_info:getProperty("type") == FUN_BUILD_CELLAR) then   
        local nextParas = m_info:getProperty("nextLevelParas");
        local nextVec = CCCommonUtilsForLua:splitString(nextParas, ",");
        if(tonumber(m_info:getProperty("starRate")) < 0 or CCCommonUtilsForLua:isFunOpenByKey("glory_warehouse") == false) then
            if (#nextVec>=4 and #(m_info:getProperty("para")) >=4) then
                self.m_para1Node:setVisible(true);--wood
                self.m_onetext:setString(CCCommonUtilsForLua:call("getResourceNameByType",WorldResourceType.Wood));
                self.m_oneleft:setString(m_info:getProperty("para")[1]);
                local next1Msg = getAddStr(m_info:getProperty("para")[1], nextVec[1], false, true);
                self.m_oneright:setString(next1Msg);
                self.m_para2Node:setVisible(true);--food
                self.m_twotext:setString(CCCommonUtilsForLua:call("getResourceNameByType",WorldResourceType.Food))
                self.m_twoleft:setString(m_info:getProperty("para")[4]);
                local next2Msg = getAddStr(m_info:getProperty("para")[4], nextVec[4], false, true);
                self.m_tworight:setString(next2Msg);
                tmpCnt = 2;
                local mlv = FunBuildController:call("getMainCityLv")
                if (mlv>=FunBuildController:call("getInstance"):getProperty("building_base_k3")) then
                    self.m_para3Node:setVisible(true);--iron
                    self.m_threetext:setString(CCCommonUtilsForLua:call("getResourceNameByType",WorldResourceType.Iron))
                    self.m_threeleft:setString(m_info:getProperty("para")[3]);
                    local next3Msg = getAddStr(m_info:getProperty("para")[3], nextVec[3], false, true);
                    self.m_threeright:setString(next3Msg);
                    tmpCnt = tmpCnt + 1;
                end
                if (mlv>=FunBuildController:call("getInstance"):getProperty("building_base_k4")) then
                    self.m_para4Node:setVisible(true);
                    self.m_fourtext:setString(CCCommonUtilsForLua:call("getResourceNameByType",WorldResourceType.Stone));
                    self.m_fourleft:setString(m_info:getProperty("para")[2]);
                    local next4Msg = getAddStr(m_info:getProperty("para")[2], nextVec[2], false, true);
                    self.m_fourright:setString(next4Msg);
                    tmpCnt = tmpCnt + 1;
                end
            end
        else
            local nextBuffPara = {};
            local showBuff = false;
            if (#nextVec>=5) then
                nextBuffPara = CCCommonUtilsForLua:splitString(nextVec[5], "_");
                if (#nextBuffPara > 2) then
                    showBuff = true;
                end
            end
            if (showBuff) then
                -- 111919=升星可掠夺安全资源\n掠夺比例:{0}%\n单次上限：{1}\n每日上限：{2}
                local d1 = tonumber(nextBuffPara[2]);
                local d2 = tonumber(nextBuffPara[3]);
                self.m_desToStar:setString(getLang("111919", nextBuffPara[1], CC_CMDITOA(d1),  CC_CMDITOA(d2)));
            else 
                self.m_desToStar:setString(getLang(m_info:getProperty("starDescription")));
            end
            if(CCCommonUtilsForLua:isIosAndroidPad()) then
                self.m_desToStar:setSystemFontSize(18);
            else
                self.m_desToStar:setSystemFontSize(22);
            end
        end
    elseif (m_info:getProperty("type") == FUN_BUILD_BARRACK) then
        local nextParas = m_info:getProperty("nextLevelParas");
        local nextVec = CCCommonUtilsForLua:splitString(nextParas, ",");
        if (#nextVec)>=2 and #(m_info:getProperty("para"))>=2 then
            self.m_para1Node:setVisible(true);
            self.m_onetext:setString(getLang("102213"));
            self.m_oneleft:setString(m_info:getProperty("para")[1]);
            local next1Msg = getAddStr(m_info:getProperty("para")[1], nextVec[1], false, true);
            self.m_oneright:setString(next1Msg);
            self.m_para2Node:setVisible(true);
            self.m_twotext:setString(getLang("102264"));
            self.m_twoleft:setString(m_info:getProperty("para")[2].."%");
            local next2Msg = getAddStr(m_info:getProperty("para")[2], nextVec[2], true, true);
            self.m_tworight:setString(next2Msg);
            tmpCnt = 2;
        end
    elseif(m_info:getProperty("type") == FUN_BUILD_WALL) then
        local nextParas = m_info:getProperty("nextLevelParas");
        local nextVec = CCCommonUtilsForLua:splitString(nextParas, ",");
        if(m_info:getProperty("starRate") < 0 or CCCommonUtilsForLua:isFunOpenByKey("glory_wall") == false) then
            if (#nextVec>=2 and #(m_info:getProperty("para"))>=2) then
                self.m_para1Node:setVisible(true);
                self.m_onetext:setString(getLang("102185"));
                self.m_oneleft:setString(m_info:getProperty("para")[1]);
                local next1Msg = getAddStr(m_info:getProperty("para")[1], nextVec[1], false, true);
                self.m_oneright:setString(next1Msg);
                
                self.m_para2Node:setVisible(true);
                self.m_twotext:setString(getLang("102206"));
                self.m_twoleft:setString(m_info:getProperty("para")[2]);
                local next2Msg = getAddStr(m_info:getProperty("para")[2], nextVec[2], false, true);
                self.m_tworight:setString(next2Msg);
                tmpCnt = 2;
            end
        else
            local nextBuffPara = {};
            local showBuff = false;
            if (#nextVec>=3) then
                nextBuffPara = CCCommonUtilsForLua:splitString(nextVec[3], "_");
                if (#nextBuffPara > 1) then
                    showBuff = true;
                end
            end
            -- 111920       升星可抵挡联盟大炮伤害\n抵挡概率:{0}%\n抵挡伤害：{1}%
            if (showBuff) then
                self.m_desToStar:setString(getLang("111920", nextBuffPara[1], nextBuffPara[2]));
            else 
                self.m_desToStar:setString(getLang(m_info:getProperty("starDescription")));
            end
            if(CCCommonUtilsForLua:isIosAndroidPad()) then
                self.m_desToStar:setSystemFontSize(18);
            else
                self.m_desToStar:setSystemFontSize(22);
            end
        end
    elseif(m_info:getProperty("type") == FUN_BUILD_HOSPITAL) then
        local nextParas = m_info:getProperty("nextLevelParas");
        local nextVec = CCCommonUtilsForLua:splitString(nextParas, ",");
        if (#nextVec>=1 and #m_info:getProperty("para")>=1) then
            self.m_para1Node:setVisible(true);
            self.m_onetext:setString(getLang("102186"));
            self.m_oneleft:setString(m_info:getProperty("para")[1]);
            local next1Msg = getAddStr(m_info:getProperty("para")[1], nextVec[1], false, true);
            self.m_oneright:setString(next1Msg);
            tmpCnt = 1;
        end
    elseif(m_info:getProperty("type") == FUN_BUILD_TRAINFIELD) then
        local nextParas = m_info:getProperty("nextLevelParas");
        local nextVec = CCCommonUtilsForLua:splitString(nextParas, ",");
        if (#nextVec>=1 and m_info:getProperty("para").size()>=1) then
            self.m_para1Node:setVisible(true);
            self.m_onetext:setString(getLang("102228"));
            self.m_oneleft:setString(m_info:getProperty("para")[1]);
            local next1Msg = getAddStr(m_info:getProperty("para")[1], nextVec[1], false, true);
            self.m_oneright:setString(next1Msg);
            tmpCnt = 1;
        end
    elseif(m_info:getProperty("type") == FUN_BUILD_FORGE) then
        local nextParas = m_info:getProperty("nextLevelParas");
        local nextVec = CCCommonUtilsForLua:splitString(nextParas, ",");
        if (#nextVec>=2 and #m_info:getProperty("para")>=2) then
            self.m_para1Node:setVisible(true);
            self.m_onetext:setString(getLang("102362"));
            self.m_oneleft:setString(m_info:getProperty("para")[1]);
            local next1Msg = getAddStr(m_info:getProperty("para")[1], nextVec[1], true, true);
            self.m_oneright:setString(next1Msg);
            
            self.m_para2Node:setVisible(true);
            self.m_twotext:setString(getLang("102363"));
            self.m_twoleft:setString(m_info:getProperty("para")[2]);
            local next2Msg = getAddStr(m_info:getProperty("para")[2], nextVec[2], true, true);
            self.m_tworight:setString(next2Msg);
            tmpCnt = 2;
        end
    elseif(m_info:getProperty("type") == FUN_BUILD_ARROW_TOWER) then 
        local vecItems = CCCommonUtilsForLua:splitString(m_info:getProperty("starInformation"), "|");
        local curAtk = "";
        local nextAtk = "";
        local curSpd = "";
        local nextSpd = "";
        if (m_info:getProperty("starNum") < #vecItems) then
            local curMsg = "";
            local nextMsg = "";
            if(m_info:getProperty("starNum") == 0) then
                local vecLvItems = CCCommonUtilsForLua:splitString(m_info:getProperty("information"), "|");
                curMsg = vecLvItems[31];
                nextMsg = vecItems[m_info:getProperty("starNum")+2];
            else
                curMsg = vecItems[m_info:getProperty("starNum") + 1];
                nextMsg = vecItems[m_info:getProperty("starNum")+2];
            end
            local cellItems = CCCommonUtilsForLua:splitString(curMsg, ";");
            local cellNextItems = CCCommonUtilsForLua:splitString(nextMsg, ";");
            if (#cellItems>=3 and #cellNextItems>=3) then
                local atkStr = cellItems[2];
                local spdStr = cellItems[3];
                local nextAtkStr = cellNextItems[2];
                local nextSpdStr = cellNextItems[3];
                local tinyItem1 = CCCommonUtilsForLua:splitString(atkStr, ",");
                curAtk = tinyItem1[2];
                local nexttinyItem1 = CCCommonUtilsForLua:splitString(nextAtkStr, ",");
                nextAtk = nexttinyItem1[2];
                local tinyItem2 = CCCommonUtilsForLua:splitString(spdStr, ",");
                curSpd = tinyItem2[2];
                local nexttinyItem2 = CCCommonUtilsForLua:splitString(nextSpdStr, ",");
                nextSpd = nexttinyItem2[2];
            end
        end
        
        self.m_para1Node:setVisible(true);
        self.m_onetext:setString(getLang("102259"));
        self.m_oneleft:setString(curAtk);
        local next1Msg = getAddStr(curAtk, nextAtk, false, true);
        self.m_oneright:setString(next1Msg);
        
        self.m_para2Node:setVisible(true);
        self.m_twotext:setString(getLang("102260"));
        self.m_twoleft:setString(curSpd);
        local next2Msg = getAddStr(curSpd, nextSpd, true, true);
        self.m_tworight:setString(next2Msg);
        tmpCnt = 2;
    elseif(m_info:getProperty("type") == FUN_BUILD_TAVERN) then
        local nextParas = m_info:getProperty("nextLevelParas");
        local nextVec = CCCommonUtilsForLua:splitString(nextParas, ",");
        if (#nextVec>=2 and #m_info:getProperty("para")>=2) then
            self.m_para1Node:setVisible(true);
            self.m_onetext:setString(getLang("102219"));
            self.m_oneleft:setString(m_info:getProperty("para")[1]);
            local next1Msg = getAddStr(m_info:getProperty("para")[1], nextVec[1], false, true);
            self.m_oneright:setString(next1Msg);
            
            self.m_para2Node:setVisible(true);
            self.m_twotext:setString(getLang("102220"));
            self.m_twoleft:setString(m_info:getProperty("para")[2]);
            local next2Msg = getAddStr(m_info:getProperty("para")[2], nextVec[2], false, false);
            self.m_tworight:setString(next2Msg);
            tmpCnt = 2;
        end
    elseif(m_info:getProperty("type") == FUN_BUILD_SMITHY) then
        local nextParas = m_info:getProperty("nextLevelParas");
        local nextVec = CCCommonUtilsForLua:splitString(nextParas, ",");
        if (#nextVec>=1 and #m_info:getProperty("para")>=1) then
            self.m_para1Node:setVisible(true);
            self.m_onetext:setString(getLang("102311"));
            self.m_oneleft:setString(m_info:getProperty("para")[1]);
            local next1Msg = getAddStr(m_info:getProperty("para")[1], nextVec[1], false, true);
            self.m_oneright:setString(next1Msg);
            tmpCnt = 1;
        end
    elseif(m_info:getProperty("type") == FUN_BUILD_BARRACK1 or m_info:getProperty("type") == FUN_BUILD_BARRACK2 or m_info:getProperty("type") == FUN_BUILD_BARRACK3 or m_info:getProperty("type") == FUN_BUILD_BARRACK4) then
        local barrackdes = self:getBarrackDes(m_info:getProperty("type"),m_info:getProperty("starNum"));
        self.m_desToStar:setString(barrackdes);
        if(CCCommonUtilsForLua:isIosAndroidPad()) then
            self.m_desToStar:setSystemFontSize(18);
        else
            self.m_desToStar:setSystemFontSize(22);
        end

    elseif(m_info:getProperty("type") == FUN_BUILD_STABLE) then
        local nextParas = m_info:getProperty("nextLevelParas");
        local nextVec = CCCommonUtilsForLua:splitString(nextParas, ",");
        if (#nextVec>=3 and #m_info:getProperty("para")>=3) then
            self.m_para1Node:setVisible(true);
            self.m_onetext:setString(getLang("102218"));
            self.m_oneleft:setString(m_info:getProperty("para")[1]);
            local next1Msg = getAddStr(m_info:getProperty("para")[1], nextVec[1], false, true);
            self.m_oneright:setString(next1Msg);
            
            self.m_para2Node:setVisible(true);
            self.m_twotext:setString(getLang("102221"));
            self.m_twoleft:setString(m_info:getProperty("para")[2]);
            local next2Msg = getAddStr(m_info:getProperty("para")[2], nextVec[2], false, true);
            self.m_tworight:setString(next2Msg);
            
            self.para3Node:setVisible(true);
            self.m_threetext:setString(getLang("102258"));
            self.m_threeleft:setString(m_info:getProperty("para")[3]);
            local next3Msg = getAddStr(m_info:getProperty("para")[3], nextVec[3], false, true);
            self.m_threeright:setString(next3Msg);
            tmpCnt = 3;
        end
    elseif(m_info:getProperty("type") == FUN_BUILD_SACRIFICE) then
        self.m_desToStar:setString(getLang(m_info:getProperty("starTip")));
        if(CCCommonUtilsForLua:isIosAndroidPad()) then
            self.m_desToStar:setSystemFontSize(18);
        else
            self.m_desToStar:setSystemFontSize(22);
        end
    elseif(m_info:getProperty("type") == FUN_BUILD_SCIENE or m_info:getProperty("type") == FUN_BUILD_HIGHTECH) then
        self.m_desToStar:setString(getLang(m_info:getProperty("starDescription")));
        if(CCCommonUtilsForLua:isIosAndroidPad()) then
            self.m_desToStar:setSystemFontSize(18);
        else
            self.m_desToStar:setSystemFontSize(22);
        end
    elseif (m_info:getProperty("type") == FUN_BUILD_WATCH_TOWER) then
        local nextParas = m_info:getProperty("nextLevelParas");
        local nextVec = CCCommonUtilsForLua:splitString(nextParas, ",");
 
        local t_v = {};
        if (#nextVec >= 3) then
            t_v = CCCommonUtilsForLua:splitString(nextVec[3], "_");
        end
        -- 102545   升星可提高侦查速度
        if (#t_v>0 and m_info:getProperty("starNum") < 4) then
            self.m_desToStar:setString(getLang("102545", nextVec[3]));
        -- 102547=升星可侦查对方防护罩剩余时间
        elseif (#t_v >1 and m_info:getProperty("starNum") >= 4 and m_info:getProperty("starNum") < 5) then
            self.m_desToStar:setString(getLang("102547"));
        else 
            self.m_desToStar:setString(getLang(m_info:getProperty("starDescription")));
        end
        if(CCCommonUtilsForLua:isIosAndroidPad()) then
            self.m_desToStar:setSystemFontSize(18);
        else
            self.m_desToStar:setSystemFontSize(22);
        end

    end
    if (tmpCnt==1) then
        self.m_para1Node:setPositionY(-10);
    elseif (tmpCnt==2) then
        self.m_para1Node:setPositionY(20);
        self.m_para2Node:setPositionY(-40);
    elseif (tmpCnt==3) then
        self.m_para1Node:setPositionY(25);
        self.m_para2Node:setPositionY(-20);
        self.para3Node:setPositionY(-65);
    end
end

function UpStarView:helpLoc(  )
    local hightLoc = cc.Director:getInstance():getIFWinSize().height ;
    local widthLoc = cc.Director:getInstance():getIFWinSize().width ;
    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.m_tipBtn:setPosition(ccp(widthLoc - 60,hightLoc - 180));
    else
        self.m_tipBtn:setPosition(ccp(widthLoc - 30,hightLoc - 90));
    end    
end

function UpStarView:BrownProgressShow(  )
    local m_info = FunBuildController:call("getFunbuildForLua", self.m_buildId);
    local spr = CCLoadSprite:createSprite("zongditiao.png");
    local pt=cc.ProgressTimer:create(spr);
    pt:setMidpoint(ccp(0.5,0.5));
    pt:setPosition(ccp(-2,-40));
    pt:setType(1);
    self.m_prograssShowNode:addChild(pt,1);
    local t = cc.ProgressTo:create(ALLTIME*(m_info:getProperty("starRate")+10)/100 ,(self.StarRateCur+10)*90/360);  --100为进度条所占度数
    pt:setScale(1.8);
    pt:runAction(t);
end

function UpStarView:YellowProgressShow(  )
    local m_info = FunBuildController:call("getFunbuildForLua", self.m_buildId);
    local spr = CCLoadSprite:createSprite("yellowditiao.png");
    local pt=cc.ProgressTimer:create(spr);
    pt:setMidpoint(ccp(0.5,0.5));
    pt:setPosition(ccp(-2,-40));
    pt:setType(1);
    self.m_prograssShowNode:addChild(pt,1);
    local m_proto=cc.ProgressTo:create(ALLTIME*m_info:getProperty("starRate")/100,self.StarRateCur*90/360);  --100为进度条所占度数
    pt:setScale(1.8);
    pt:runAction(m_proto);
    self:playParticle();    
end

function UpStarView:onTipBtnClick(  )
    local pf = cc.Application:getInstance():getTargetPlatform()
    if (pf ~= cc.PLATFORM_OS_IPHONE and pf ~= cc.PLATFORM_OS_IPAD) then
         GlobalData:call("shared"):setProperty("isBind", true)
    end
    FaqHelper:call("showSingleFAQ", "45215");
end

function UpStarView:onInstantClick(  )
    if (self.m_pos <=0) then
        local m_info = FunBuildController:call("getFunbuildForLua", self.m_buildId);--进度条显示
        if (m_info:getProperty("type") == FUN_BUILD_MAIN and m_info:getProperty("level")==(GlobalData:call("shared"):getProperty("shield_base") -1)) then
            local function yes()
                self:showWarningInstantUp()
            end
            YesNoDialog:show(getLang("108588",tostring(GlobalData:call("shared"):getProperty("shield_base"))), yes)
        else 
            self:showWarningInstantUp();
        end
    else
        self:showWarningInstantUp();
    end    
end

function UpStarView:onCreateOrUpClick(  )
    local qid = QueueController:call("getInstance"):call("canMakeItemByType",QueueType.TYPE_BUILDING, self._tmpTime);
    if(QID_MAX == qid) then
        local st = true;
        if (self.m_qid ~= QID_MAX) then
            local qInfo = QueueController:call("getQueueInfoByQid",self.m_qid);
            if (qInfo:getProperty("endTime") ~=0) then --获取的是2号队列但是已开启，可能空闲， 也可能不空闲但是秒cd时间 要小于 1号队列
                local lastTime = qInfo:getProperty("endTime") - LuaController:call("getWorldTime");
                self:showRentQueueDialog(lastTime);  --如果二号队列 剩余有效时间能满足 ，提示秒2号队列； 不满足，提示租用
                self.m_bRent=false;
                st = false;
            else
                if(FunBuildController:call("getMainCityLv") >= 3) then
                    local qInfo = QueueController:call("getQueueInfoByQid",BUILD_QUEUE_2ND);
                    local curTime = LuaController:call("getWorldTime")
                    if(qInfo:getProperty("endTime") ~=0 and qInfo:getProperty("endTime") <= curTime) then --租用二号队列，目前二号队列 未开启
                        self.m_bRent=true;
                        self:showRentQueueDialog(0);
                        st = false;
                    else  --二号队列有效 且 二号队列正在使用中 且 m_qid 是一号队列， 一号队列正在使用中， 一号队列的秒cd时间最小
                        --提示秒一号队列， 即 提示秒 m_qid 的队列
                        CCCommonUtilsForLua:call("flyHint", "icon_time.png", "", getLang("160261"))
                        CCSafeNotificationCenter:call("postNotification", MSG_BUILD_CELL)
                    end
                else 
                    --二号队列暂时不能开启，可以提示 3级城堡后开启二级队列， 或者 提示 秒一号队列cd
                    CCCommonUtilsForLua:call("flyHint", "icon_time.png", "", getLang("102120"))
                    CCSafeNotificationCenter:call("postNotification", MSG_BUILD_CELL)
                end
            end
        end
    else 
        if (self.m_pos <=0) then
            local m_info = FunBuildController:call("getFunbuildForLua", self.m_buildId);--进度条显示
            if (m_info:getProperty("type") == FUN_BUILD_MAIN and m_info:getProperty("level")==(GlobalData:call("shared"):getProperty("shield_base")-1)) then
                local function yes()
                    self:onOkUp()
                end
                YesNoDialog:show(getLang("108588",tostring(GlobalData:call("shared"):getProperty("shield_base"))), yes)
            else
                self:onOkUp();
            end
        else
            self:onOkUp();
        end
    end
   
end

function UpStarView:playParticle( )
    local pt0 = cc.p(19.4,218.5);
    local pt1 = cc.p(46.2,225.4);
    local pt2 = cc.p(98.6,234.8);
    local pt3 = cc.p(143.6,231.2);
    local pt4 = cc.p(195.0,212.6);
    local pt5 = cc.p(239.2,184.0);
    local pt6 = cc.p(272.2,148.3);
    local pt7 = cc.p(288.6,100.8);
    local pt8 = cc.p(288.6,58.0);
    local pt9 = cc.p(274.2,4.4);
    local pt10 = cc.p(247.2,-34.8);
    
    self.m_pointArray = {pt0,pt1,pt2,pt3,pt4,pt5,pt6,pt7,pt8,pt9,pt10};
    
    self.PaticleEff1= ParticleController:call("createParticle", string.format("RaisingStars_%d", 1))
    self.PaticleEff1:setScale(1.5);
    self.PaticleEff1:setPosition(pt0);
    self.m_prograssShowNode:addChild(self.PaticleEff1,1);
    self.PaticleEff2= ParticleController:call("createParticle", string.format("RaisingStars_%d", 2))
    self.PaticleEff2:setScale(1.5);
    self.PaticleEff2:setPosition(pt0);
    self.m_prograssShowNode:addChild(self.PaticleEff2,2);
    
    local dt = ALLTIME*1.0/10;
    local forward2 = cc.MoveTo:create(dt, pt1);
    local forward3 = cc.MoveTo:create(dt, pt2);
    local forward4 = cc.MoveTo:create(dt, pt3);
    local forward5 = cc.MoveTo:create(dt, pt4);
    local forward6 = cc.MoveTo:create(dt, pt5);
    local forward7 = cc.MoveTo:create(dt, pt6);
    local forward8 = cc.MoveTo:create(dt, pt7);
    local forward9 = cc.MoveTo:create(dt, pt8);
    local forward10 = cc.MoveTo:create(dt, pt9);
    local forward11 = cc.MoveTo:create(dt, pt10);

    local function callback( )
        self:callback()
    end
    local function callback2( )
        self:callback2()
    end
    local call  = cc.CallFunc:create(callback);
    local call2  = cc.CallFunc:create(callback2);

    self.m_progresscnt = 0;
    self.m_progresscnt_2 = 0;
    self.sc = cc.Sequence:create(call,forward2,call,forward3,call,forward4,call,forward5,call,forward6,call,
                            forward7,call,forward8,call,forward9,call,forward10,call,forward11,call);
    self.sc2 = cc.Sequence:create(call2,forward2:clone(),call2,forward3:clone(),call2,forward4:clone(),
                             call2,forward5:clone(),call2,forward6:clone(),call2,forward7:clone(),call2,
                             forward8:clone(),call2,forward9:clone(),call2,forward10:clone(),call2,
                             forward11:clone(),call2);
    
    self.PaticleEff1:runAction(self.sc);
    self.PaticleEff2:runAction(self.sc2);
end

function UpStarView:callback()
    if self.m_progresscnt*10 == self.StarRateCur then
        self.PaticleEff1:stopAction(self.sc);
        self.m_prograssShowNode:removeChild(self.PaticleEff1);
        if self.StarRateCur == 90 then
            local fame = CCLoadSprite:createSprite("rongyuxunzhang.png");
            fame:setPosition(ccp(243.9,-37.2));
            self.m_seek:addChild(fame,20);
            local delayS = function()
                self:StopTimeParticle()
            end
            performWithDelay(self,delayS,0.01)
        end
    end
    self.m_progresscnt = self.m_progresscnt + 1;   
end

function UpStarView:callback2()
    if self.m_progresscnt_2*10 == self.StarRateCur then
        self.PaticleEff2:stopAction(sc2);
        self.m_prograssShowNode:removeChild(self.PaticleEff2);
        self.PaticleEff2= ParticleController:call("createParticle", string.format("RaisingStars_%d", 2))
        if self.m_progresscnt_2 == 10 then
            self.PaticleEff2:setScale(3);
        elseif self.m_progresscnt_2 == 8 or self.m_progresscnt_2 == 9 then
            self.PaticleEff2:setScale(2);
        else
            self.PaticleEff2:setScale(1.5);
        end
        self.PaticleEff2:setPosition(self.m_pointArray[self.m_progresscnt_2 + 1]);
        self.m_prograssShowNode:addChild(self.PaticleEff2,2);
    end
    self.m_progresscnt_2 = self.m_progresscnt_2 + 1;
end

function UpStarView:StopTimeParticle(fTime)
    for i=1,6 do
        local particle = ParticleController:call("createParticle", string.format("RaisingStars_fin_%d", i))
        particle:setPosition(ccp(243.9,-37.2));
        particle:setScale(1);
        self.m_seek:addChild(particle);
    end
end


function UpStarView:updateLuckydayLbl(fdt)
    if RecallController.getInstance():isRecallOpen() then
        self.m_luckyDayLabel:setVisible(true);
        self.m_luckyDayLabel:setString(getLang("151275"));
    else
        local luckyday = CLuckdayController:call("getInstance")
        if self.m_pos <= 0 and luckyday:call("checkLuckyDayType",4) then
            self.m_luckyDayLabel:setVisible(true);
            self.m_luckyDayLabel:setString(luckyday:call("getLuckyDayEffectDialog"));
        else 
            self.m_luckyDayLabel:setVisible(false);
        end
    end
end

function UpStarView:createOneInfoCell(type, need_res, cur_res, curX, curY, _itemH, m_sRes, luckydayReduce)
    if tonumber(need_res) > 0 then
        local real_res = 0;
        local cost_res = need_res;
        local offset = 0;
        if tonumber(luckydayReduce) > 0 then
            real_res = need_res/(1 - luckydayReduce);
            offset = 10;
        end
        local item3 = UpStarCell:create(0, type, cost_res, false, real_res);
        if CCCommonUtilsForLua:isIosAndroidPad() then
            item3:setScale(0.4);
        end
        item3:setPosition(ccp(curX, curY + offset));
        item3:setTouchNode(self.m_infoList,self.m_buildId);
        self.m_scrollView:addChild(item3);
        self.curY = _itemH + offset + curY;        
        local tmpSub = cost_res - cur_res;
        if tmpSub>0 then
            self._resGold = CCCommonUtilsForLua:call("getResGlodByType", type, tmpSub) + self._resGold;
            self.m_sRes = tmpSub;
            if m_sRes == WorldResourceType.Stone then
                self.m_lston = tmpSub
            elseif m_sRes == WorldResourceType.Iron then
                self.m_liron = tmpSub
            elseif m_sRes == WorldResourceType.Food then
                self.m_lfood = tmpSub
            elseif m_sRes == WorldResourceType.Wood then
                self.m_lwood = tmpSub
            end
        end
    end
end

function UpStarView:showWarningInstantUp()
    local name = "";    
    if(self.m_pos <=0) then
        local m_info = FunBuildController:call("getFunbuildForLua", self.m_buildId);--进度条显示
        name = m_info:getProperty("name");
    else
        local dictInfo = LocalController:call("shared"):call("DBXMLManager"):call("getObjectByKey",tostring(self.m_buildId));
        name = dictInfo:valueForKey("name"):getCString();
    end
    local showString = getLang("102498",getLang(name));
    local function callback() self:onOkInstantUp() end
    local callfunc = cc.CallFunc:create(callback)
    YesNoDialog:call("showButtonAndGold", showString, callfunc, self.m_btnMsgLabel:getString(), self._tmpGold)
end

function UpStarView:onOkInstantUp()
    SoundController:call("sharedSound"):call("playEffects", Music_Sfx_city_build)    
    for i=1,#self.willUnlockItems do
        cc.UserDefault:getInstance():setStringForKey(self.willUnlockItems[i], "1")
    end
    cc.UserDefault:getInstance():flush()
    
    if (self.m_pos <=0) then
        local m_info = FunBuildController:call("getFunbuildForLua", self.m_buildId);--进度条显示
        local upstar = 1;
        local force = false;
        if (m_info:getProperty("state") == FUN_BUILD_NORMAL and FunBuildController:call("getInstance"):call("startUpFunBuild",self.m_buildId,self._tmpGold,force,upstar)) then
            self.m_isReturn = false;
            CCSafeNotificationCenter:call("postNotification", MSG_MAINSCENCE_GOBACK)
            PopupViewController:call("removeAllPopupView")
        end
    else 
        if(FunBuildController:call("getInstance"):call("startOpenFunBuild",self.m_buildId, self.m_pos,self. _tmpGold)) then
            self.m_isReturn = false;
            local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE);
            if( layer ) then
                layer:call("hideTmpBuild",self.m_pos);
            end
            CCSafeNotificationCenter:call("postNotification", MSG_MAINSCENCE_GOBACK);
            PopupViewController:call("removeAllPopupView")
        end
    end
end


function UpStarView:onYesRent()
    if(self.m_bRent==true) then
        QueueController:call("getInstance"):call("rentQueue",BUILD_QUEUE_2ND, self.m_rentTime,self.m_bRent);
    else
        QueueController:call("getInstance"):call("rentQueue",self.m_qid, self.m_rentTime,self.m_bRent);
    end
    self.m_bRent=false;
end

function UpStarView:showRentQueueDialog(lastTime)
    if (lastTime < self._tmpTime) then --第二队列剩余时间不满足升级所需时间，此时提示租用第二队列
        lastTime = math.max(0, lastTime);
        local needTime = self._tmpTime - lastTime;
        local baseTime = FunBuildController:call("getInstance"):getProperty("building_base_k8")
        local needDay = math.ceil(needTime*1.0/86400);
        local minDay = baseTime / 86400 ;
        needDay = math.max(needDay, minDay);
        local day = 0;
        if(needDay%minDay ~= 0)then
            local tmp = math.floor(needDay*1.0/minDay);
            day = tmp+1;
            needDay = day * minDay;
        else
            day = needDay/minDay;
        end
        needTime = day * baseTime;
        local needCost = day * FunBuildController:call("getInstance"):getProperty("building_base_k9")
        self.m_rentTime = needTime;
        
        local showTip = getLang("102297", tostring(needDay));
        local t2 = "";
        if (self.m_pos <=0) then
            local m_info = FunBuildController:call("getFunbuildForLua", self.m_buildId);--进度条显示
            if(m_info:getProperty("level") > 0) then
                t2 = getLang("102502",getLang(m_info:getProperty("name")));
            else
                t2 = getLang("102503",getLang(m_info:getProperty("name")));
            end
        else
            local dictInfo = LocalController:call("shared"):call("DBXMLManager"):call("getObjectByKey",tostring(self.m_buildId));
            t2 = getLang("102503",getLang(dictInfo:valueForKey("name"):getCString()));
        end
        local function yes()
            self:onYesRent()
        end
        YesNoDialog:call("showQueueConfirm",showTip,yes,getLang("102501"),t2,lastTime,self._tmpTime,getLang("102174"),needCost)
    else --提示秒二号队列
        CCCommonUtilsForLua:call("flyHint", "icon_time.png", "", getLang("160261"))
        CCSafeNotificationCenter:call("postNotification", MSG_BUILD_CELL);
    end
end

function UpStarView:onOkUp( )
    if (self._resGold>0) then
        local _dialog = "102312"; --升级提示
        local _btnDialog = "102104";
        if (self.m_pos > 0) then
            _dialog = "102313"; --建造提示
            _btnDialog = "102126";
        end        
        local function onLastUp() self:onLastUp() end
        local handler = self:registerHandler(onLastUp) 
        local view = ConfirmDialogView:call("createForLua", self.m_lfood,self.m_lwood,self.m_liron,self.m_lstone,0,self._resGold,handler,getLang(_dialog),getLang(_btnDialog));
        PopupViewController:call("addPopupView", view)

    else 
        self:onLastUp();
    end
end

function UpStarView:onLastUp()
    SoundController:call("sharedSound"):call("playEffects", Music_Sfx_city_build)    
    for i=1,(#self.willUnlockItems) do
        cc.UserDefault:getInstance():setStringForKey(self.willUnlockItems[i], "1")
    end
    cc.UserDefault:getInstance():flush();
    
    local isForce = false;
    if (self._resGold>0) then
        isForce = true;
    end
    if (self.m_pos <=0) then
        local m_info = FunBuildController:call("getFunbuildForLua", self.m_buildId);--进度条显示
        local upstar = 1;
        if (m_info:getProperty("state") == FUN_BUILD_NORMAL and FunBuildController:call("getInstance"):call("startUpFunBuild",self.m_buildId, self._resGold, isForce, upstar)) then
            self.m_isReturn = false;
            local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE);
            if( layer ) then
                layer:call("showBuildBtns",self.m_buildId);
            end
            ImperialScene:call("getInstance"):call("showBuildBtns",self.m_buildId)
            PopupViewController:call("removeAllPopupView")
        end
    else 
        if FunBuildController:call("getInstance"):call("startOpenFunBuild",self.m_buildId, self.m_pos,self._resGold) then
            self.m_isReturn = false;
            local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE);
            if( layer ) then
                layer:call("hideTmpBuild",self.m_pos);
            end
            ImperialScene:call("getInstance"):call("showBuildBtns",self.m_buildId)            
            PopupViewController:call("removeAllPopupView")
        end
    end
end


function UpStarView:getBarrackDes(type,starnum)
    local result = "";
    if(starnum == 10) then
        result = " "
        return result;
    end
    local tempWorld = ""
    if type == FUN_BUILD_BARRACK1 then
        tempWorld = "160105"
    elseif type == FUN_BUILD_BARRACK2 then
        tempWorld = "160106"
    elseif type == FUN_BUILD_BARRACK3 then
        tempWorld = "160107"
    elseif type == FUN_BUILD_BARRACK4 then
        tempWorld = "160108"
    end
    result = getLang(tempWorld,CC_ITOA(starnum+1),CC_ITOA(starnum+1) );
    return result;
end


return UpStarView
-------------------------------------------- UpStarView End --------------------------------------------


