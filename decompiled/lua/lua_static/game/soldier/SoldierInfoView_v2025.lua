require("game.command.fireandcomman")
local Glory6Manager = require("game.Glory6.Glory6Manager")
local ARMY_NUM_CHANGE = "armyNumChange"
local SKILL_MSG_CHANGE = "skill_msg_change"
local CELLNUM = 3
local Touch_Default = 1--//默认touch优先级
local Touch_Popup_Item = 2--//嵌入面板内元素touch优先级
local Touch_Popup = 3--//嵌入面板touch优先级
local Touch_Imperial_City = 4--//主城建筑touch优先级
local SOLDIERHCELLW = 580

local FUN_BUILD_FORT = 416000
local FORT_FIRE = "fort.destory"
local MSG_TROOP_NUMS_REFRESH = "msg_troop_nums_refresh"
local FLT_MIN = 0
SoldierInfoView_v2025 = class("SoldierInfoView_v2025", function() return PopupBaseView:call("create") end)

local SoldierSkillCell = class("SoldierSkillCell", function() return CCIFTouchNode:call("create")  end)
SoldierSkillCell.__index = SoldierSkillCell

local SoldierScrollHView = class("SoldierScrollHView", function() return cc.Layer:create() end)
SoldierScrollHView.__index = SoldierScrollHView

local SoldierScrollHCell = class("SoldierScrollHCell", function() return CCTableViewTouchIFCell:call("create") end)
SoldierScrollHCell.__index = SoldierScrollHCell

local SoldierScrollFortCell = class("SoldierScrollFortCell", function() return CCTableViewTouchIFCell:call("create") end)
SoldierScrollFortCell.__index = SoldierScrollFortCell

function SoldierInfoView_v2025:create(info, buildingId,Idvect, bscroll)
    local ret = SoldierInfoView_v2025.new()
    if bscroll == nil then
        bscroll = true
    end
    if ret:initView(info, buildingId,Idvect, bscroll) == false then
      return nil
    end
    return ret
end

function SoldierInfoView_v2025:initView(info, buildingId,Idvect, bscroll)
    self.m_info = info
    self.m_buildingId = buildingId
    self.m_hireNum = 0
    self.m_editOpen = false
    
    self.m_Idvect = Idvect
    self.m_bscroll = bscroll
    self.m_binit = -1

    if (self:init(true,0) == false) then
        return false;
    end

    self:setHDPanelFlag(true);
    local m_isFort = math.floor(self.m_buildingId/1000) == FUN_BUILD_FORT;
    local index = math.floor(self.m_buildingId/1000000) - 423 + 200;
    CCLoadSprite:call("doResourceByCommonIndex",502, true);
    CCLoadSprite:call("doResourceByCommonIndex",510, true);
    CCLoadSprite:call("loadDynamicResourceByName", "SoldierRecruitment_slow_face")
    -- self.onOkclick = function() self:onOkclick() end
    -- self.onSubClick = function() self:onSubClick() end
    -- self.onAddClick = function() self:onAddClick() end
   
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "SoldierInfoView_v2025.ccbi"
    local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(tmpCCB)
    local winSize = getWinSize()
    self:setContentSize(winSize);
    local extH = self:call("getExtendHeight");
    self.m_mainNode:setPositionY(self.m_mainNode:getPositionY()+extH/2);
    self.m_bgColorLayer:setContentSize(cc.size(self.m_bgColorLayer:getContentSize().width, self.m_bgColorLayer:getContentSize().height+extH));
    self.m_bgColorLayer:setPositionY(self.m_bgColorLayer:getPositionY() - extH);
    
    self.m_index = 0;
    self.m_Toright = 0;
    self.m_binit = 1;
    --dump(self.m_Idvect, "self.m_Idvect")
    self.m_Idvect = tableReverse(self.m_Idvect)
    local armyId = self.m_info:getProperty("armyId")
    -- print("SoldierMoreInfoView initview armyId == ",armyId)
    --dump(self.m_Idvect, "self.m_Idvect")
    local ret = false
    for index = 1,#(self.m_Idvect) do
        if self.m_Idvect[index] == armyId then
            self.m_index = index--index--#self.m_Idvect - index
            ret = true
            break
        end
    end
    local soldiersH = SoldierScrollHView:create(self.m_Idvect,self.m_buildingId,self.m_index,self.m_bscroll,self);
    self.m_soldierHNode:addChild(soldiersH);

    self.m_titlename:setString(getLang("115885"))
    self.m_subtitlename2:setString(getLang("361014"))
    
    local fun_trapBuff = FunOpenController:isUnlock("fun_trapBuff")

    self.m_pNodeEffect:setVisible(fun_trapBuff)

    self.m_pLabelTag:setString(getLang("103644"))
    self.m_pLabeleffect:setString(getLang("103645"))

    local range = self.m_info:getProperty("range")/10;
    range = math.max(range, 1);
    self.m_numTxt:setString(_lang_1("104907", ""));
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        setMaxScaleXByWidth(self.m_numTxt, 170)
    else
        setMaxScaleXByWidth(self.m_numTxt, 75)
    end

    self.m_numValue:setString(CC_CMDITOA(self.m_info:getProperty("free")));

   
    CCCommonUtilsForLua:call("setButtonTitle", self.m_okBtn, getLang("102121"));
    
    local thunmImg = CCLoadSprite:createSprite("huadongtiao1.png")
	local progImg = CCLoadSprite:createSprite( "Common666_1tili.png") 
	local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "prestige_jindutiao_bg2.png")
    m_sliderBg:setContentSize(self.m_barNode:getContentSize())
    m_sliderBg:setVisible(false)
    progImg:setScaleY((self.m_barNode:getContentSize().height - 6) / progImg:getContentSize().height)
	self.m_trainSlider  = CCSliderBar:call("createSlider",m_sliderBg,progImg,thunmImg) 
	self.m_trainSlider:setAnchorPoint(CCPoint(0.5,0.5))
	self.m_trainSlider:setPosition(CCPoint(self.m_barNode:getContentSize().width / 2,self.m_barNode:getContentSize().height / 2))
	self.m_trainSlider:setEnabled( true )
	self.m_trainSlider:setMinimumValue( 0 )
	self.m_trainSlider:setMaximumValue( 1 )
	self.m_trainSlider:call("setProgressScaleX", 280 / progImg:getContentSize().width)
    -- self.m_trainSlider:call("setLimitMoveValueEx",25);
    -- self.m_trainSlider:setTouchPriority(Touch_Popup);

    local function valueChanged(pSender)
        MyPrint("m_trainSlider valueChanged1")
        self:sliderCallBack()
    end
    self.m_trainSlider:addHandleOfControlEvent(valueChanged, CCControlEventValueChanged)
    self.m_barNode:addChild(self.m_trainSlider, 1);
    
    local editSize = self.m_editBoxNode:getContentSize();
    local editpic = CCLoadSprite:call("createScale9Sprite","frame_3.png");
    editpic:setContentSize(editSize);
    editpic:setInsetBottom(1);
    editpic:setInsetTop(1);
    editpic:setInsetRight(1);
    editpic:setInsetLeft(1);
    self.m_editBox = CCEditBox:create(editSize,editpic);
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC);
    self.m_editBox:setText("0");
    -- self.m_editBox:setDelegate();
    self.m_editBox:setMaxLength(12);
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE);
    self.m_editBox:setPosition(ccp(editSize.width/2, editSize.height/2));
    self.m_editBoxNode:addChild(self.m_editBox);
    
    self:refreshNum();
    self.m_jieguNode:setVisible(false);
    self.m_pLayerColorBG:setVisible(false);


    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then

        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)

    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        elseif event == "cleanup" then
            self:onCleanUp()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    local function editCB (strEventName,pSender)
        if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            -- print("self.m_editOpen = true")
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self:editBoxReturn(self.m_editBox:getText())         
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            self:editBoxTextChanged(self.m_editBox:getText())     
        end
    end
    self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
    return true;
end

function SoldierInfoView_v2025:addBatchNode(node,name)
    local tbg = CCLoadSprite:call("loadResource",name);
    local tBatchNode = CCSpriteBatchNode:createWithTexture(tbg:getTexture());
    
    local children = node:getChildren()
    for i = 1, #children do
        local bg = children[i]
        bg:removeFromParent();
        tBatchNode:addChild(bg);
    end
    node:addChild(tBatchNode);
end

function SoldierInfoView_v2025:editBoxTextChanged(text)
    -- print("SoldierInfoView_v2025:editBoxTextChanged")
    -- local temp = text;
    -- size_t pos = temp.find_first_not_of("1234567890");
    -- while (pos!=std::string::npos) do
    --     temp.replace(pos, 1, "");
    --     pos = temp.find_first_not_of("1234567890");
    -- end

    local temp = ""
    for s in string.gmatch(text, "%d") do
        temp = temp .. s
    end
    if temp == "" then
        temp = "0"
    end
    local a = tonumber(temp);
    local aaaa = CC_CMDITOA(a);
    self.m_editBox:setText(aaaa);
end

function SoldierInfoView_v2025:refreshData(index, Toright)
    if(self.m_index < 1 or self.m_index > #self.m_Idvect)then
        return;
    end
    self.m_index = index;
    self.m_Toright = Toright;

    if(self.m_index < 1 or self.m_index > #self.m_Idvect)then
        -- print("SoldierMoreInfoView:skillDatacellSet return false")
        return;
    end

    local ind = self.m_Idvect[self.m_index];
    self.m_info = GlobalData:call("getArmyFortInfoById", ind)
    self:refreshNum();
     
    
end 
function SoldierInfoView_v2025:nextAin(p)
    local dic = (p);
    if(dic)then
        self.m_binit = 0;
        local index = dic:valueForKey("m_index"):getCString();
        local Toright = dic:valueForKey("Toright"):getCString();
        self:refreshData(tonumber(index),tonumber(Toright));
    end
end 
function SoldierInfoView_v2025:onEnter()
    local function refreshNum(ref)
        self:refreshNum(ref)
    end
    -- local t = tolua.cast(self, "cc.Node")
    local handler1 = self:registerHandler(refreshNum)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, ARMY_NUM_CHANGE);
    -- self:call("setTouchMode",1);
    
    local function nextAin(p)
        -- print("refreshSkill")
        self:nextAin(p)
    end
   
    local handler2 = self:registerHandler(nextAin)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, SKILL_MSG_CHANGE);
    --  local function refreshFort(p)
    --     -- print("refreshNum")
    --     self:refreshFort(p)
    -- end

    -- -- local t = tolua.cast(self, "cc.Node")
    -- local handler1 = self:registerHandler(refreshFort)
    -- CCSafeNotificationCenter:registerScriptObserver(self, handler1, ARMY_NUM_CHANGE);

    self:call("setTouchEnabled",true);
end

function SoldierInfoView_v2025:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, ARMY_NUM_CHANGE);
    CCSafeNotificationCenter:unregisterScriptObserver(self, SKILL_MSG_CHANGE);
    self:call("setTouchEnabled",false);
end

function SoldierInfoView_v2025:onCleanUp()
    CCLoadSprite:call("doResourceByCommonIndex",502, false);
    CCLoadSprite:call("doResourceByCommonIndex",510, false);
end

function SoldierInfoView_v2025:sliderCallBack(sender, even)
    self.m_hireNum = math.floor(self.m_trainSlider:call("getValueForLua") * self.m_info:getProperty("free"));
    self:refreshNum();
end

function SoldierInfoView_v2025:editBoxReturn()
    -- print("SoldierInfoView_v2025:editBoxReturn")
    local numStr = self.m_editBox:getText();
    numStr = string.gsub(numStr, ",", "");

    local num = tonumber(numStr);
    if num>self.m_info:getProperty("free")then
        num = self.m_info:getProperty("free");
    elseif(num<0) then
        num=0;
    end
    self.m_hireNum = num;
    if(self.m_info:getProperty("free")<=0)then
        self.m_trainSlider:call("setValueForLua", 0.0);
    else
        self.m_trainSlider:call("setValueForLua", 1.0 * num / self.m_info:getProperty("free"));
    end
    if self.m_info:getProperty("free")<=0 then
        self.m_trainSlider:setTouchEnabled(false);
    else
        self.m_trainSlider:setTouchEnabled(true);
    end
end

function SoldierInfoView_v2025:refreshNum(p)
    
   -- self.m_hireNum = self.m_info:getProperty("free");
    
    self.m_editBox:setText(CC_CMDITOA(self.m_hireNum));
    if(self.m_hireNum>0) then
        self.m_okBtn:setEnabled(true);
    else
        self.m_okBtn:setEnabled(false);
    end
    self.m_numValue:setString(CC_CMDITOA(self.m_info:getProperty("free")));
    local maxStr = "/"..CC_CMDITOA(self.m_info:getProperty("free"));
    if(self.m_info:getProperty("free")<=0) then
        self.m_trainSlider:setTouchEnabled(false);
    else
        self.m_trainSlider:setTouchEnabled(true);
    end
    

    local ind = self.m_Idvect[self.m_index];

    local fun_trapBuff = FunOpenController:isUnlock("fun_trapBuff")
    if  fun_trapBuff then 
        local strEff = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "arms", ind, "effect_des"))
        self.m_pLabeleffect1:setString(strEff)
    end 

    local strKill = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "arms", ind, "kill_des"))
    self.m_pLabelTag1:setString(strKill)
end

function SoldierInfoView_v2025:onOkclick(pSender, pCCControlEvent)
    if(self.m_hireNum>0) then
        if(self.m_info:getProperty("isArmy")) then
            local function callback()
                self:goToDismissAction()
            end
            YesNoDialog:show(getLang("102317"), callback)
        else
            local function callback()
                self:goToDismissAction()
            end
            YesNoDialog:show(getLang("102318"), callback)
        end
    end
    self.m_jieguNode:setVisible(false);
    self.m_pLayerColorBG:setVisible(false);
end

function SoldierInfoView_v2025:goToDismissAction()
    if(self.m_info:getProperty("isArmy"))then
        local fire = fireandcomman:create(self.m_info:getProperty("armyId"), self.m_hireNum);
        fire:send();
    else
        local fire = fireandcomman:create(self.m_info:getProperty("armyId"), self.m_hireNum, FORT_FIRE);
        fire:send();
    end
    self.m_hireNum = 0;
    self.m_trainSlider:call("setValueForLua", 1.0 * self.m_hireNum / self.m_info:getProperty("free"));
end

function SoldierInfoView_v2025:onAddClick()
    local value = self.m_trainSlider:call("getValueForLua") * self.m_info:getProperty("free")+1;
    if(self.m_info:getProperty("free")<=0)then
        self.m_trainSlider:call("setValueForLua", 0.0);
    else
        self.m_trainSlider:call("setValueForLua", 1.0 * value / self.m_info:getProperty("free"));
    end
end

function SoldierInfoView_v2025:onSubClick()
    local value = self.m_trainSlider:call("getValueForLua") * self.m_info:getProperty("free")-1;
    if(self.m_info:getProperty("free")<=0) then
        self.m_trainSlider:call("setValueForLua", 0.0);
    else
        self.m_trainSlider:call("setValueForLua", 1.0 * value / self.m_info:getProperty("free"));
    end
end

function SoldierInfoView_v2025:onCloseclick()
    PopupViewController:call("getInstance"):call("goBackPopupView");
end

function SoldierInfoView_v2025:onCloseBtn()
    PopupViewController:call("getInstance"):call("goBackPopupView")
end
function SoldierInfoView_v2025:onInfoDetailClick()
    local btn = pSender;
    local tag = btn:getTag();
    local descVec = {};
    self.m_info:call("getAttrDesc",tag, descVec);
    local title = getLang(descVec[0]);
    local info = getLang(descVec[1]);
    PopupViewController:call("getInstance"):call("addPopupView",TipsNewView:create(title,info));
end

function SoldierInfoView_v2025:onTouchBegan(x, y)
    if (self.m_jieguNode:isVisible() and not touchInside(self.m_bgColorLayerS, x,y)) then
        if (self.m_editOpen) then
            self.m_editOpen = false;
            return false;
        end
        return true;
    elseif (touchInside(self.m_jieguSp, x,y)) then
        return true;
    elseif (not touchInside(self.m_touchNode, x,y)) then
        return true;
    end
    self.m_editOpen = false;
    return false;
end

function SoldierInfoView_v2025:onTouchEnded(x, y)
    if (self.m_jieguNode:isVisible() and not touchInside(self.m_bgColorLayerS, x,y)) then
        self.m_jieguNode:setVisible(false);
        self.m_pLayerColorBG:setVisible(false);
    elseif (touchInside(self.m_jieguSp, x,y)) then
        self.m_jieguNode:setVisible(true);
        self.m_pLayerColorBG:setVisible(true);
    elseif (not touchInside(self.m_touchNode, x,y)) then
        self:onCloseclick();
    end
end
-------------------------------------------------------------------------------------------------------
SoldierMoreInfoView = class("SoldierMoreInfoView", function() return PopupBaseView:call("create") end)
SoldierMoreInfoView.__index = SoldierMoreInfoView

function SoldierMoreInfoView:create(info, buildingId,Idvect, bscroll)
    if bscroll == nil then
        bscroll = true
    end
    local ret = SoldierMoreInfoView.new()
    if ret:initView(info,buildingId,Idvect,bscroll) == false then
        return nil
    end
    -- print("SoldierMoreInfoView:create success")
    return ret
end

function SoldierMoreInfoView:initView(info,buildingId,Idvect,bscroll)

    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_skill")
	CCLoadSprite:call("loadDynamicResourceByName", "newMarch_body")
	CCLoadSprite:call("loadDynamicResourceByName", "newMarch_head")
    
    self.m_info = info
    self.m_buildingId = buildingId
    self.m_hireNum = 0
    self.m_editOpen = false
    self.m_Idvect = Idvect
    self.m_bscroll = bscroll
    self.m_binit = -1

    if (self:init(true,0) == false) then
        return false;
    end

    self:setHDPanelFlag(true)
    local m_isFort = math.floor(self.m_buildingId/1000) == FUN_BUILD_FORT;
    CCLoadSprite:call("doResourceByCommonIndex",200, true);
    CCLoadSprite:call("doResourceByCommonIndex",202, true);
    CCLoadSprite:call("doResourceByCommonIndex",502, true);
    CCLoadSprite:call("doResourceByCommonIndex",510, true);
    CCLoadSprite:call("doResourceByCommonIndex",4, true);
    CCLoadSprite:call("doResourceByCommonIndex",7, true);

    --self.m_bgColorLayerS:setVisible(true)
    -- self.onOkclick = function() self:onOkclick() end
    -- self.onSubClick = function() self:onSubClick() end
    -- self.onAddClick = function() self:onAddClick() end
    -- self.onInfoDetailClick = function() self:onInfoDetailClick() end

    --加载新面板
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "SoldierMoreInfoview_v2025.ccbi"
    local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(tmpCCB)
    local winSize = getWinSize()
    self:setContentSize(winSize);
    local extH = self:call("getExtendHeight");
    local subExtH = extH - 160;
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        subExtH = extH - 20;
    end

    self.m_jieguNode:setVisible(false);
    self.m_pLayerColorBG:setVisible(false);
    self.m_topNode:setPositionY(self.m_topNode:getPositionY() + subExtH/2);
    self.m_bottomNode:setPositionY(self.m_bottomNode:getPositionY() - subExtH/2);
    --//////
    self.m_BG:setContentSize(cc.size(self.m_BG:getContentSize().width,self.m_BG:getContentSize().height + subExtH))
    self.m_BG1:setContentSize(cc.size(self.m_BG1:getContentSize().width,self.m_BG1:getContentSize().height + subExtH))
    --////
    -- self.m_leftbar:setContentSize(cc.size(self.m_leftbar:getContentSize().width + subExtH,self.m_leftbar:getContentSize().height))
    --/////
    -- self.m_rightbar:setContentSize(cc.size(self.m_rightbar:getContentSize().width + subExtH,self.m_rightbar:getContentSize().height))
    --//////
    -- self.m_midBG:setContentSize(cc.size(self.m_midBG:getContentSize().width,self.m_midBG:getContentSize().height + subExtH))
    --//////
    --//滚动区域设置
    self.m_infoList:setPositionY(self.m_infoList:getPositionY() - subExtH)
    self.m_infoList:setContentSize(cc.size(self.m_infoList:getContentSize().width,self.m_infoList:getContentSize().height + subExtH))

    self.m_pListBg:setContentSize(cc.size(self.m_pListBg:getContentSize().width,self.m_pListBg:getContentSize().height + subExtH))
    self.m_pListBg:setPositionY(self.m_infoList:getContentSize().height)
    self.m_pListBg1:setPositionY(self.m_infoList:getContentSize().height)

    self.m_scrollNode = CCNode:create();
    self.m_scrollNode:setZOrder(10)
    self.m_scrollView = CCScrollView:create(self.m_infoList:getContentSize());
    self.m_scrollView:setDirection(kCCScrollViewDirectionVertical);
    self.m_scrollView:addChild(self.m_scrollNode);
    self.m_infoList:addChild(self.m_scrollView);
    self.m_index = 0;
    self.m_Toright = 0;
    self.m_binit = 1;
    --dump(self.m_Idvect, "self.m_Idvect")
    self.m_Idvect = tableReverse(self.m_Idvect)
    local armyId = self.m_info:getProperty("armyId")
    -- print("SoldierMoreInfoView initview armyId == ",armyId)
    --dump(self.m_Idvect, "self.m_Idvect")
    local ret = false
    for index = 1,#(self.m_Idvect) do
        if self.m_Idvect[index] == armyId then
            self.m_index = index--index--#self.m_Idvect - index
            ret = true
            break
        end
    end
    if not ret then
        return false
    end
    self:skillDatacellSet();
    self:sliderShow();
    self:editOper();
    if(self.m_info:getProperty("isArmy"))then
        CCCommonUtilsForLua:call("setButtonTitle",self.m_okBtn, getLang("102135"));
    else
        CCCommonUtilsForLua:call("setButtonTitle",self.m_okBtn, getLang("102121"));
    end
    --//更新数字
    self:refreshNum();
    self.m_titlename:setString(getLang("102271"));
    self.m_subtitlename2:setString(getLang("160112"));
    self.m_subtitlename3:setString(getLang("103698"));
    --//士兵横向滑动
    local soldiersH = SoldierScrollHView:create(self.m_Idvect,self.m_buildingId,self.m_index,self.m_bscroll);
    self.m_soldierHNode:addChild(soldiersH);
    
    local function editCB (strEventName,pSender)
        if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self:editBoxReturn(self.m_editBox:getText())         
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            self:editBoxTextChanged(self.m_editBox:getText())     
        end
    end
    self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等

    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        elseif event == "cleanup" then
            self:onCleanUp()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    local function touchHandle( eventType, x, y )
        -- print("SoldierMoreInfoView touchHandle")
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then

        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    -- print("SoldierMoreInfoView registerScriptTouchHandler")
    return true;
end

function SoldierMoreInfoView:editOper()
    local editSize = self.m_editBoxNode:getContentSize();
    local editpic = CCLoadSprite:call("createScale9Sprite","frame_3.png");
    editpic:setContentSize(editSize);
    editpic:setInsetBottom(1);
    editpic:setInsetTop(1);
    editpic:setInsetRight(1);
    editpic:setInsetLeft(1);
    self.m_editBox = CCEditBox:create(editSize,editpic );
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC);
    self.m_editBox:setText("0");
    -- self.m_editBox:setDelegate();
    self.m_editBox:setMaxLength(12);
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE);
    self.m_editBox:setPosition(ccp(editSize.width/2, editSize.height/2));
    self.m_editBoxNode:addChild(self.m_editBox);
end

function SoldierMoreInfoView:goToDismissAction()
    if(self.m_index < 1 or self.m_index > #self.m_Idvect)then
        return;
    end
    local ind = self.m_Idvect[self.m_index];
    --//更新数据
    local m_info = GlobalData:call("getArmyInfoById", ind)
    if(m_info:getProperty("isArmy")) then
        local fire = fireandcomman:create(self.m_info:getProperty("armyId"), self.m_hireNum);
        fire:send();
    else
        local fire = fireandcomman:create(self.m_info:getProperty("armyId"), self.m_hireNum,FORT_FIRE);
        fire:send();
    end
    self.m_hireNum = 0;
    self.m_trainSlider:call("setValueForLua", 1.0 * self.m_hireNum / m_info:getProperty("free"));
end

function SoldierMoreInfoView:onOkclick()
    if(self.m_index < 1 or self.m_index > #self.m_Idvect)then
        return;
    end
    local ind = self.m_Idvect[self.m_index];
    --//更新数据
    local m_info = GlobalData:call("getArmyInfoById", ind);
    if(self.m_hireNum>0)then
        if(m_info:getProperty("isArmy"))then
            local function callback()
                self:goToDismissAction()
            end
            YesNoDialog:show(getLang("102317"), callback)
        else
            local function callback()
                self:goToDismissAction()
            end
            YesNoDialog:show(getLang("102318"), callback)
        end
    end
    self.m_jieguNode:setVisible(false);
    self.m_pLayerColorBG:setVisible(false);
end

function SoldierMoreInfoView:onAddClick()
    if(self.m_index < 1 or self.m_index > #self.m_Idvect)then
        return;
    end
    local ind = self.m_Idvect[self.m_index];
    --//更新数据
    local m_info = GlobalData:call("getArmyInfoById", ind);
    local value = self.m_trainSlider:getValue()* m_info:getProperty("free")+1;
    if(m_info:getProperty("free")<=0)then
        self.m_trainSlider:call("setValueForLua", 0.0);
    else
        self.m_trainSlider:call("setValueForLua", 1.0 * value / m_info:getProperty("free"));
    end
end

function SoldierMoreInfoView:onSubClick()
    if(self.m_index < 1 or self.m_index > #self.m_Idvect)then
        return;
    end
    local ind = self.m_Idvect[self.m_index];
    --//更新数据
    local m_info = GlobalData:call("getArmyInfoById", ind);
    local value = self.m_trainSlider:call("getValueForLua") * m_info:getProperty("free")-1;
    if(m_info:getProperty("free")<=0)then
        self.m_trainSlider:call("setValueForLua", 0.0);
    else
        self.m_trainSlider:call("setValueForLua", 1.0 * value / m_info:getProperty("free"));
    end
end

function SoldierMoreInfoView:sliderShow()
 

    local thunmImg = CCLoadSprite:createSprite("huadongtiao1.png")
	local progImg = CCLoadSprite:createSprite( "Common666_1tili.png") 
	local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "prestige_jindutiao_bg2.png")
    m_sliderBg:setContentSize(self.m_barNode:getContentSize())
    m_sliderBg:setVisible(false)
    progImg:setScaleY((self.m_barNode:getContentSize().height - 6) / progImg:getContentSize().height)
	self.m_trainSlider = CCSliderBar:call("createSlider",m_sliderBg,progImg,thunmImg) 
	self.m_trainSlider:setAnchorPoint(CCPoint(0.5,0.5))
	self.m_trainSlider:setPosition(CCPoint(self.m_barNode:getContentSize().width / 2,self.m_barNode:getContentSize().height / 2))
	self.m_trainSlider:setEnabled( false )
	self.m_trainSlider:setMinimumValue( 0 )
	self.m_trainSlider:setMaximumValue( 1 )
	self.m_trainSlider:call("setProgressScaleX", 280 / progImg:getContentSize().width)
    self.m_trainSlider:setTag(1);
    

    local function valueChanged(pSender)
        MyPrint("m_trainSlider valueChanged")
        self:sliderCallBack()
    end
    self.m_trainSlider:addHandleOfControlEvent(valueChanged, CCControlEventValueChanged)
    self.m_barNode:addChild(self.m_trainSlider, 1);
end

function SoldierMoreInfoView:sliderCallBack()
    if(self.m_index < 1 or self.m_index > #self.m_Idvect)then
        -- print("SoldierMoreInfoView:sliderCallBack index error")
        return;
    end
    local ind = self.m_Idvect[self.m_index];
    --//更新数据
    local m_info = GlobalData:call("getArmyInfoById", ind);
    if self.m_trainSlider:call("getValueForLua") < 0 then
        self.m_trainSlider:call("setValueForLua", 0.0)
    end
    self.m_hireNum = math.floor(self.m_trainSlider:call("getValueForLua") * m_info:getProperty("free"));
    self:refreshNum();
end

function SoldierMoreInfoView:onTouchBegan(x,y)
    if (self.m_jieguNode:isVisible() and not touchInside(self.m_bgColorLayerS, x,y)) then
        if (self.m_editOpen) then
            self.m_editOpen = false;
            return false;
        end
        return true;
    elseif(touchInside(self.m_toLeft,x,y) and self.m_leftenable) then
        return true;
    elseif(touchInside(self.m_toRight,x,y) and self.m_rightenable)then
        return true;
    elseif (touchInside(self.m_jieguSp, x,y)) then
        return true;
    end
    -- print("SoldierMoreInfoView:onTouchBegan fail")
    self.m_editOpen = false;
    return false;
end

function SoldierMoreInfoView:onTouchEnded(x,y)
    if (self.m_jieguNode:isVisible() and not touchInside(self.m_bgColorLayerS, x,y)) then
        self.m_jieguNode:setVisible(false);
        self.m_pLayerColorBG:setVisible(false);
        self.m_trainSlider:setEnabled( false )
        -- print("m_jieguNode:setVisible false")
    elseif (touchInside(self.m_toLeft, x,y))then
        self:onToLeft(nil, x,y);
    elseif (touchInside(self.m_toRight, x,y)) then
        self:onToRight(nil, x,y);
    elseif (touchInside(self.m_jieguSp, x,y)) then
        -- print("m_jieguNode:setVisible true")
        self.m_jieguNode:setVisible(true);
        self.m_pLayerColorBG:setVisible(true);
        self.m_trainSlider:setEnabled(true)
        self.m_trainSlider:call("setValueForLua", 0.0);
        self:refreshNum();
    end
end

function SoldierMoreInfoView:skillDatacellSet()
    -- print("SoldierMoreInfoView:skillDatacellSet")
    local curX = 0;
    local curY = 0;
    local _itemH = 123;
    if(self.m_index < 1 or self.m_index > #self.m_Idvect)then
        -- print("SoldierMoreInfoView:skillDatacellSet return false")
        return;
    end

    local ind = self.m_Idvect[self.m_index];
    local armyInfo = GlobalData:call("getArmyInfoById", ind)
    local info = FunBuildController:call("getInstance"):call("getFunbuildForLua",(self.m_buildingId));
    self.m_scrollNode:removeAllChildren(false);

    --【Awen】是否祷告礼堂可强化 
    local _isStreng = false
    local _buildInfo = FunBuildController:call("getFunbuildForLua", self.m_buildingId)
    if CCCommonUtilsForLua:isFunOpenByKey("11_p6_arms") and Glory6Manager.checkIsUnLock(ind) == false and _buildInfo then
        _isStreng = atoi(_buildInfo:getProperty("starNum")) >= 6
    end

    local newArmy = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","arms",ind,"new_arms"))
    if newArmy > 1 then
        local featureicon = CCCommonUtilsForLua:call("getPropByIdGroup","arms",ind,"featureicon")
        local featureiconList = string.split(featureicon, ";")
        local size = featureiconList and #featureiconList or 0
        for i = size, 1, -1 do
            local tempItem = SoldierSkillCell:create(ind, self.m_buildingId, i - 1, self, _isStreng);
            self.m_scrollNode:addChild(tempItem);
            if (self.m_binit == 0) then
                if (self.m_Toright == 1) then
                    tempItem:setPosition(ccp(curX+640, curY));
                else
                    tempItem:setPosition(ccp(curX-640, curY));
                end
                tempItem:playAnimation(i, self.m_Toright);
            else
                tempItem:setPosition(ccp(curX, curY));
            end
            curY = curY + _itemH;
        end
    else
        --/*升星的cell格外生成*/
        local starLvRes = tonumber(GlobalData:call("shared"):getProperty("soldierskillStar"));
        if(info:getProperty("level") >= starLvRes or armyInfo:call("isNewArms"))then
            -- print("SoldierMoreInfoView:skillDatacellSet init")
            local item1 = SoldierSkillCell:create(ind,self.m_buildingId,3,self, _isStreng);
            if (self.m_binit == 0) then                                                 --//非初始化
                if (self.m_Toright == 1) then                                             --  //向右走
                    item1:setPosition(ccp(curX+640, curY));
                else                                                              --//向左走
                    item1:setPosition(ccp(curX-640, curY));
                end
                --//播放动画
                item1:playAnimation(4,self.m_Toright);
            else                                                              --//初始化
                item1:setPosition(ccp(curX, curY));
            end
            self.m_scrollNode:addChild(item1);
            curY = curY + _itemH;
        end
        --/*其他的cells*/
        for i = 0, CELLNUM - 1 do
            local tempItem = SoldierSkillCell:create(ind,self.m_buildingId,CELLNUM - 1 -i,self, _isStreng);
            self.m_scrollNode:addChild(tempItem);
            if (self.m_binit == 0) then
                if (self.m_Toright == 1) then
                    tempItem:setPosition(ccp(curX+640, curY));
                else
                    tempItem:setPosition(ccp(curX-640, curY));
                end
                tempItem:playAnimation(CELLNUM - i,self.m_Toright);
            else
                tempItem:setPosition(ccp(curX, curY));
            end
            curY = curY + _itemH;
        end
    end
    --//设置显示位置
    self.m_scrollView:setContentSize(cc.size(self.m_infoList:getContentSize().width,curY));
    self.m_scrollView:setContentOffset(ccp(0, self.m_infoList:getContentSize().height - curY));

    self.m_curnum:setString(CC_CMDITOA(armyInfo:getProperty("free")));
end

function SoldierMoreInfoView:editBoxTextChanged(editBox, text)  
    local temp = ""
    for s in string.gmatch(text, "%d") do
        temp = temp .. s
    end
    if temp == "" then
        temp = "0"
    end
    local a = tonumber(temp);
    local aaaa = CC_CMDITOA(a);
    self.m_editBox:setText(aaaa);
end

function SoldierMoreInfoView:editBoxReturn(text)
    if(self.m_index < 1 or self.m_index > #self.m_Idvect)then
        return;
    end
    local ind = self.m_Idvect[self.m_index];
    --//更新数据
    local m_info = GlobalData:call("getArmyInfoById", ind);
    local numStr = self.m_editBox:getText();
    if(numStr ~= "") then
        numStr = string.gsub(numStr,",","")
    end
    local num = atoi(numStr);
    if(num>m_info:getProperty("free"))then
        num = m_info:getProperty("free"); 
    elseif(num<0)then
        num=0;
    end
    self.m_hireNum = num;
    if(m_info:getProperty("free")<=0)then
        self.m_trainSlider:call("setValueForLua", 0.0);
    else
        self.m_trainSlider:call("setValueForLua", 1.0 * num / m_info:getProperty("free"));
    end
    if(m_info:getProperty("free")<=0)then
        self.m_trainSlider:setTouchEnabled(false);
    else
        self.m_trainSlider:setTouchEnabled(true);
    end
end

function SoldierMoreInfoView:refreshSkill(p)
    local dic = (p);
    if(dic)then
        self.m_binit = 0;
        local index = dic:valueForKey("m_index"):getCString();
        local Toright = dic:valueForKey("Toright"):getCString();
        self:refreshData(tonumber(index),tonumber(Toright));
    end
end

function SoldierMoreInfoView:refreshNum(p)
    if(self.m_index < 1 or self.m_index > #self.m_Idvect)then
        return;
    end
    local ind = self.m_Idvect[self.m_index];
    --//更新数据
    local m_info = GlobalData:call("getArmyInfoById", ind);
   -- self.m_hireNum = m_info:getProperty("free")
    -- end
    -- if self.m_hireNum>m_info:getProperty("free") then
    --     self.m_hireNum = m_info:getProperty("free")
    -- end
    self.m_editBox:setText(CC_CMDITOA(self.m_hireNum));
    if(self.m_hireNum>0)then
        self.m_okBtn:setEnabled(true);
    else
        self.m_okBtn:setEnabled(false);
    end
    self.m_curnum:setString(CC_CMDITOA(m_info:getProperty("free")));
    local maxStr = "/"..CC_CMDITOA(m_info:getProperty("free"));
    if(m_info:getProperty("free")<=0)then
       -- self.m_trainSlider:setTouchEnabled(false);
    else
      -- self.m_trainSlider:setTouchEnabled(true);
    end
end

function SoldierMoreInfoView:onEnter()
    -- print("SoldierMoreInfoView:onEnter")
    self:call("setTouchEnabled",true)

    local function refreshNum(p)
        -- print("refreshNum")
        self:refreshNum(p)
    end
    local function refreshSkill(p)
        -- print("refreshSkill")
        self:refreshSkill(p)
    end
    -- local t = tolua.cast(self, "cc.Node")
    local handler1 = self:registerHandler(refreshNum)
    local handler2 = self:registerHandler(refreshSkill)

    CCSafeNotificationCenter:registerScriptObserver(self, handler1, ARMY_NUM_CHANGE);
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, SKILL_MSG_CHANGE);

    local function openUpgrade(p)
        self:openUpgrade(p)
    end
    local handler3 = self:registerHandler(openUpgrade)
    CCSafeNotificationCenter:registerScriptObserver(self, handler3, "armyUpgrade_click");

    self:refreshNum()
end

function SoldierMoreInfoView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "armyUpgrade_click");
    CCSafeNotificationCenter:unregisterScriptObserver(self, ARMY_NUM_CHANGE);
    CCSafeNotificationCenter:unregisterScriptObserver(self, SKILL_MSG_CHANGE);
    
    -- // 触摸无效
    -- _eventDispatcher:removeEventListener(_touchListener);
    -- _touchListener = nil;
end

function SoldierMoreInfoView:openUpgrade( params )
    local tbl = dictToLuaTable(params)
    if CCCommonUtilsForLua:call("isFunOpenByKey", "army_upgrade") and tbl.m_buildingLevel and tbl.m_openArms then
        local view = Drequire("game.armyUpgrade.armyUpgradeView_v2025"):create(tbl.armyId, tbl.m_buildingLevel, tbl.m_openArms)
        PopupViewController:addPopupInView(view)
        self:call("closeSelf")
    end
end
function SoldierMoreInfoView:onCleanUp()
    CCLoadSprite:call("doResourceByCommonIndex",502, false);
    CCLoadSprite:call("doResourceByCommonIndex",510, false);
    CCLoadSprite:call("doResourceByCommonIndex",4, false);
    CCLoadSprite:call("doResourceByCommonIndex",7, false);
end

function SoldierMoreInfoView:onToLeft(x,y)
    -- print("oldierMoreInfoView:onToLeft")
    if(self.m_index < 1 or self.m_index > #self.m_Idvect)then
        return;
    end
    if (self.m_index ~= 1)then
        self.m_index = self.m_index -1;
    end
    -- print("self.m_index == ",self.m_index)
    self:refreshData(self.m_index,0);
    self:arrowState();
end

function SoldierMoreInfoView:onToRight(x,y)
    -- print("oldierMoreInfoView:onToRight")
    if(self.m_index < 1 or self.m_index > #self.m_Idvect)then
        return;
    end
    if (self.m_index + 1 ~= #self.m_Idvect + 1) then
        self.m_index = self.m_index + 1;
    end
    -- print("self.m_index == ",self.m_index)
    self:refreshData(self.m_index,0);
    self:arrowState();
end

function SoldierMoreInfoView:arrowState()
    if (self.m_index <= 1) then
        CCCommonUtilsForLua:call("setSpriteGray", self.m_toLeft, true)
        CCCommonUtilsForLua:call("setSpriteGray", self.m_toRight, false)
        self.m_leftenable = false
        self.m_rightenable = true
        return
    end

    if (self.m_index >= #self.m_Idvect) then
        CCCommonUtilsForLua:call("setSpriteGray", self.m_toRight, true)
        CCCommonUtilsForLua:call("setSpriteGray", self.m_toLeft, true)
        self.m_leftenable = true
        self.m_rightenable = false
        return
    end

    CCCommonUtilsForLua:call("setSpriteGray", self.m_toRight, false)
    CCCommonUtilsForLua:call("setSpriteGray", self.m_toLeft, false)
    self.m_leftenable = true
    self.m_rightenable = true
end

function SoldierMoreInfoView:refreshData(index, Toright)
    if(self.m_index < 1 or self.m_index > #self.m_Idvect)then
        return;
    end
    self.m_index = index;
    self.m_Toright = Toright;
    self:skillDatacellSet();
end

function SoldierMoreInfoView:onCloseClick()
    CCSafeNotificationCenter:call("postNotification", MSG_TROOP_NUMS_REFRESH)
    PopupViewController:call("getInstance"):call("goBackPopupView");
end
-------------------------------------------------------------------------------------------------------
function SoldierSkillCell:create(ind, buildingId, index, parView, isStreng)
    local ret = SoldierSkillCell.new()
    if ret:initView(ind, buildingId, index, parView, isStreng) == false then
        return nil
    end
    return ret
end

function SoldierSkillCell:initView(ind, buildingId, index, parView, isStreng)
    self.m_ind = ind
    self.m_buildingId = buildingId
    self.m_index = index
    self.m_clickArea = parView.m_infoList
    self.m_isStreng = isStreng
    self.parView = parView
    self:call("setLua",true)
    
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "SoldierSkillCell_v2025.ccbi"
    local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(tmpCCB)

    -- //加载技能的按钮图标
    CCLoadSprite:call("doResourceByCommonIndex",502, true);
    -- setCleanFunction([](){
    --     CCLoadSprite::doResourceByCommonIndex(502, false);
    -- });
    self:getIconButton();
    -- //加载dialog描述
    self:getSkillDescrip();
    -- //升星模式
    if(self.m_index == 3)then
        self:starMode();
    end

    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        elseif event == "cleanup" then
            self:onCleanUp()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            -- self:onTouchMoved(x,y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:refresh()
    return true;
end

function SoldierSkillCell:refresh()
   --【Awen】祷告礼堂可强化标志
   self.m_nodeStreng:setVisible(false)
    if CCCommonUtilsForLua:isFunOpenByKey("11_p6_arms") and Glory6Manager.armyData and self.m_isStreng then
        local _ownedItem = getToolCount(211509)	--211509:骑士纹章
        if _ownedItem > 0 then
			local _skillList = string.split(CCCommonUtilsForLua:call("getPropByIdGroup","arms",self.m_ind,"new_skill"), ';')
            if self.m_index + 1 <= #_skillList then
                self.v_skillId = _skillList[self.m_index + 1]
                if Glory6Manager.armyData[self.v_skillId] and Glory6Manager.getStrenType(Glory6Manager.armyData[self.v_skillId].nowSkillId) ~= StrenType.TopMax then
                    local _cost = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","p6_arms",self.v_skillId,"item")) or 0
					_cost = _cost + Glory6Manager.getTodayStrenCount() * Glory6Manager.strenAddK2
                    if _ownedItem >= _cost then
                        self.m_nodeStreng:setVisible(true)
                        self.m_labelStreng:setString(getLang("139246"))   --139246=可强化
                    end
                end
            end
        end
    end    
end

function SoldierSkillCell:playAnimation(time,Toright)
    if (time==0) then
        return;
    end
    self:stopAllActions();
    self:setScale(1);
    local scaleTo2 = nil;
    if (Toright == 1) then
        scaleTo2 = cc.MoveTo:create(0.2,ccp(self:getPositionX()-640, self:getPositionY()));
    else
        scaleTo2 = cc.MoveTo:create(0.2,ccp(self:getPositionX()+640, self:getPositionY()));
    end
    
    self:runAction(cc.Sequence:create(cc.DelayTime:create((time-1)*0.15),scaleTo2));
end

function SoldierSkillCell:callback()
end

function SoldierSkillCell:getSkillDescrip()
    local tag = self.m_index;
    local m_info = GlobalData:call("getArmyInfoById", self.m_ind);
    local descVec = {};
    m_info:call("getAttrDesc",tag, descVec);
    -- print("SoldierSkillCell:getSkillDescrip")
    -- for k,v in pairs(descVec) do
    --     print("getSkillDescrip descVec,k,v == ",k,v)
    -- end
    local title = getLang(descVec[1]);
    local info = getLang(descVec[2]);
    local buildId = m_info:call("getBuildId");
    local bid = FunBuildController:call("getInstance"):call("getMaxLvBuildByType", tonumber(buildId));
    local m_buildInfo = FunBuildController:call("getInstance"):call("getFunbuildForLua",bid);
    if(m_buildInfo:getProperty("starNum") >= 1)then
        local LvVect = {};
        m_info:call("getLvInfo",self.m_index, m_buildInfo:getProperty("starNum"), LvVect);
        local lvstr = LvVect[1];
        if(atoi(lvstr) > 0)then
            title = title .. (" ");
            title = title .. ("Lv.");
            title = title .. (lvstr);
        end
    end

    self.m_skilldes:setString(info);
    self.m_lvname:setString(title);
end

function SoldierSkillCell:starMode()
    local newArmy = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","arms",self.m_ind,"new_arms"))
    if newArmy >= 0 then 
        return 
    end
    local armyInfo = GlobalData:call("getArmyInfoById", self.m_ind)
    local buildId = armyInfo:call("getBuildId");
    local bid = FunBuildController:call("getInstance"):call("getMaxLvBuildByType", tonumber(buildId));
    local m_buildInfo = FunBuildController:call("getInstance"):call("getFunbuildForLua",bid);
    -- //换肤
    local bhasGetFiveStar = m_buildInfo:getProperty("starNum") >= 5;
    if(not bhasGetFiveStar)then
        self:changeSkin();
    end
end

function SoldierSkillCell:changeSkin()
   -- self.m_mid:setVisible(true);
    -- self.m_up:setVisible(true);
    self.m_Lock:setVisible(true);
end

function SoldierSkillCell:getIconButton()
    local armyInfo = GlobalData:call("getArmyInfoById", self.m_ind)
    self:setBtnSp(self.m_infoBtn, armyInfo);
end

function SoldierSkillCell:setBtnSp(btn,m_info)
    local iconName = m_info:call("getAttrIcon",self.m_index)
    iconName = iconName .. (".png");
    local frame = CCLoadSprite:call("getSF", iconName)
    if frame then
        self.m_icon:setSpriteFrame(frame)
    end
    CCCommonUtilsForLua:setSpriteMaxSize(self.m_icon, 95)
end

function SoldierSkillCell:onEnter()
    self:call("setSwallowsTouches",false);
    -- self:call("setTouchMode",kCCTouchesOneByOne);
    self:call("setTouchEnabled",true);
    registerScriptObserver(self, self.refresh, "SoldierSkillCell:refresh")
end

function SoldierSkillCell:onExit()
    self:call("setTouchEnabled",false);
    unregisterScriptObserver(self, "SoldierSkillCell:refresh")
end

function SoldierSkillCell:onCleanUp()
    CCLoadSprite:call("doResourceByCommonIndex",502, false);
end

function SoldierSkillCell:onInfoDetailClick()
    --【Awen】打开祷告礼堂强化界面
    if CCCommonUtilsForLua:isFunOpenByKey("11_p6_arms") and self.m_nodeStreng:isVisible() and self.v_skillId then
		local view = Drequire("game.Glory6.Glory6StrengthenPopupView_v2025"):create(self.m_ind,self.v_skillId,false)
	    PopupViewController:addPopupView(view)
        return
    end

    if self.parView.m_jieguNode:isVisible() then return end
    self:infoShow();
end

function SoldierSkillCell:infoShow()
    local m_info = GlobalData:call("getArmyInfoById", self.m_ind)
    local descVec = {};
    local NextlvVec = {};
    m_info:call("getAttrDesc",self.m_index, descVec);
    -- for k,v in pairs(descVec) do
    --     print("infoShow descVec,k,v == ",k,v)
    -- end
    local title = getLang(descVec[1]);
    local info = getLang(descVec[2]);
    local buildId = m_info:call("getBuildId");
    local bid = FunBuildController:call("getInstance"):call("getMaxLvBuildByType",(tonumber(buildId)));
    local m_buildInfo = FunBuildController:call("getInstance"):call("getFunbuildForLua",bid);
    m_info:call("getNextLvInfo",self.m_index, m_buildInfo:getProperty("starNum"), NextlvVec);
    local nextlv = NextlvVec[1];
    if (title == "" or info == "" or nextlv == "") then
        return;
    end

    local newArmy = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","arms",self.m_ind,"new_arms"))
    if(self.m_index == 3 and m_buildInfo:getProperty("starNum") < 5 and newArmy == 0) then
        -- //弹出提示框
        local m_lv = self:getStarOpenLv()
        CCCommonUtilsForLua:call("flyHintWithDefault","", "", _lang_1("160114", m_lv));
    else
        PopupViewController:call("addPopupView",TipsNewView:create(title,info,self.m_buildingId,nextlv));
    end
end

function SoldierSkillCell:onTouchBegan(x,y)
    -- print("SoldierSkillCell:onTouchBegan"）
    if self.parView.m_jieguNode:isVisible() then return false end

    if (touchInside(self.m_clickArea, x, y) and touchInside(self.m_touchArea, x,y)) then
        -- print("SoldierSkillCell:onTouchBegan success")
        self.touchBegin = ccp(x,y)
        return true;
    end
    return false;
end

function SoldierSkillCell:onTouchEnded(x,y)
    local pt1 = ccp(x,y)
    local dis = math.abs(self.touchBegin.y - pt1.y);
    if (touchInside(self.m_touchArea, x,y) and dis < 30) then
        self:infoShow();
    end
    self.touchBegin = nil
end

function SoldierSkillCell:getStarOpenLv()
    local m_info = GlobalData:call("getArmyInfoById", self.m_ind);
    local armyId = m_info:getProperty("armyId")
    local StarFeatureiconNextLv = CCCommonUtilsForLua:call("getPropById", armyId, "StarFeatureiconNextLv")
    local nextItems = CCCommonUtilsForLua:splitString(StarFeatureiconNextLv, "|")
    if #nextItems == 0 then
        return ""
    end
    local nextItems2 = CCCommonUtilsForLua:splitString(nextItems[1], ";")
    if #nextItems2 < 3 then
        return ""
    end
    return nextItems2[3]
end
-------------------------------------------------------------------------------------------------------
function SoldierScrollHView:create(idData,buildingid,index,bscroll,parent)
    local ret = SoldierScrollHView.new()
    if ret:initView(idData,buildingid,index,bscroll,parent) == false then
      return nil
    end
    -- print("SoldierScrollHView create success!!!")
    return ret
end

function SoldierScrollHView:initView(idData,buildingid,index,bscroll,parent)
    self.m_idData = idData;
    self.m_buildingid = buildingid;
    self.m_index = index;

    self.m_isFort = math.floor(self.m_buildingid/1000) == FUN_BUILD_FORT;
    -- print("SoldierScrollHView self.m_buildingid self.m_index == ",self.m_buildingid,self.m_index)
    self.m_bscroll = bscroll;
    self.parent = parent
    CCLoadSprite:call("doResourceByCommonIndex",513, true);

    self.m_infolist = CCNode:create();
    self.m_infolist:setAnchorPoint(ccp(0,0));
    self.m_infolist:setContentSize(cc.size(580, 300));

    self:addChild(self.m_infolist);

    self.m_tableview = cc.TableView:create(self.m_infolist:getContentSize());
    self.m_tableview:setDirection(kCCScrollViewDirectionHorizontal);--//
    self.m_tableview:setVerticalFillOrder(kCCTableViewFillTopDown);
    self.m_tableview:setTouchMode(kCCTouchesOneByOne);
    -- self.m_tableview:setTouchPriority(Touch_Popup);
    self.m_tableview:setDelegate();
    self.m_tableview:setTouchEnabled(false);  --////我们不需要scrollview的触摸，因为太糟糕~
    self.m_infolist:addChild(self.m_tableview);
    
    local width = SOLDIERHCELLW;
    self.m_yebiaoNode = CCNode:create();
    self.m_yebiaoNode:setPosition(ccp(width/2, 10));
    local tbg = CCLoadSprite:call("loadResource","Gold_02_gold_new.png");
    self.m_tBatchNode = CCSpriteBatchNode:createWithTexture(tbg:getTexture());
    -- //加载页标node
    self:freshYebiaoNodefun(self.m_tBatchNode,self.m_index);
    self.m_yebiaoNode:addChild(self.m_tBatchNode);
    self:addChild(self.m_yebiaoNode);
    self.m_yebiaoNode:setVisible(self.m_bscroll);

    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        elseif event == "cleanup" then
            self:onCleanUp()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    local function touchHandle( eventType, x, y )
        -- print("SoldierScrollHView touchHandle")
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then

        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)

    local function scrollViewDidScroll( view )
        return self:scrollViewDidScroll(view)
    end

    local function cellSizeForTable( view, idx )
        return self:cellSizeForTable(view, idx)
    end

    local function tableCellAtIndex( view, idx )
        return self:tableCellAtIndex(view, idx)
    end

    local function numberOfCellsInTableView( view )
        return self:numberOfCellsInTableView(view)
    end

    self.m_tableview:registerScriptHandler(scrollViewDidScroll,cc.SCROLLVIEW_SCRIPT_SCROLL)
    self.m_tableview:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableview:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableview:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tableview:reloadData()

    if (self.m_index > 0  and self.m_index <= #self.m_idData) then
        self.m_tableview:setContentOffset(ccp(-1*(self.m_index-1)*SOLDIERHCELLW,0));
    end
    return true;
end

function SoldierScrollHView:onEnter()
    -- print("SoldierScrollHView:onEnter")
    self:setTouchMode(kCCTouchesOneByOne);
    self:setTouchEnabled(true);
end

function SoldierScrollHView:onExit()
    self:setTouchEnabled(false);
end

function SoldierScrollHView:onCleanUp()
    CCLoadSprite:call("doResourceByCommonIndex",513, false);
end 

function SoldierScrollHView:onTouchBegan(x,y)

    if self.parent and self.parent.m_jieguNode:isVisible() then return false end
    if(touchInside(self.m_infolist, x,y) and self.m_bscroll) then

        self.m_x = 1000;
        self.touchBegin = ccp(x,y)
        return true;
    else
        self.touchBegin = nil
    end
    return false;
end

function SoldierScrollHView:onTouchMoved(x,y)
    if touchInside(self.m_infolist, x,y) and self.m_bscroll then
        if (self.touchBegin == nil) then
            return
        end
        local dx = x - self.touchBegin.x;
        if(dx > 10 or dx < -10)then
            if(self.m_x == 1000)then
                self.m_x = self.m_tableview:getContentOffset().x;
            end
            local offX = self.m_x + dx;
            local min = self.m_tableview:minContainerOffset().x;
            local max = 200;
            if(offX > max)then
                offX = max;
            end
            if(offX < min) then
                offX = min;
            end
            self.m_tableview:setContentOffset(ccp(offX, 0), false);
        end
    end
end

function SoldierScrollHView:onTouchEnded(x,y)
    if (self.m_bscroll) then
        -- local addX = -1*SOLDIERHCELLW / 2;
        if self.touchBegin == nil then
            return
        end
        local dx = self.touchBegin.x - x;
        -- if(dx > 20)then
        --     addX = -1*SOLDIERHCELLW;
        -- elseif(dx < -20) then
        --     addX = 0;
        -- end
        -- print("addX == "..addX)
        -- print("getContentOffsetX == "..self.m_tableview:getContentOffset().x)
        -- local offSetX = math.floor((self.m_tableview:getContentOffset().x + addX) / SOLDIERHCELLW) * SOLDIERHCELLW;
        -- local minX  = self.m_tableview:minContainerOffset().x + 20;
        -- if(offSetX > 0)then
        --     offSetX = 0;
        -- end
        -- if(offSetX < minX) then
        --     offSetX = minX;
        -- end
        -- local recordindex = self.m_index;
        -- print("offSetX start == ",offSetX)
        -- self.m_index = math.floor(-1*(offSetX-20) / SOLDIERHCELLW);
        -- print("recordindex == ",recordindex)
        -- print("self.m_index == ",self.m_index)
        -- local reset = true
        local recordindex = self.m_index;
        if(dx > 20)then
            self.m_index = self.m_index + 1
        elseif(dx < -20) then
            self.m_index = self.m_index - 1
        end
        if self.m_index < 1 then
            -- reset = false
            self.m_index = 1
        elseif self.m_index > #self.m_idData then
            -- reset = false
            self.m_index = #self.m_idData
        end
        local offSetX = -1 * (self.m_index - 1) * SOLDIERHCELLW
        -- print("recordindex == ",recordindex)
        -- print("self.m_index == ",self.m_index)
        if (self.m_index ~= recordindex) then
            self:freshYebiaoNodefun(self.m_tBatchNode,self.m_index);

            local Toright = 0;
            if (self.m_index > recordindex) then
                Toright = 1;
            else
                Toright = 0;
            end
            -- print("Toright == ",Toright)
            self.m_dic = {
                m_index = self.m_index,
                Toright = tostring(Toright),
            }
            -- self:scheduleOnce(schedule_selector(SoldierScrollHView::NextAni), 0.17);
            local delayS = function()
                self:NextAni()
            end
            -- print("performWithDelay")
            local node = cc.Node:create()
            self:addChild(node)
            performWithDelay(node,delayS,0.17)
        end
        -- print("offSetX == ",offSetX)
        -- if reset == true then
            self.m_tableview:setContentOffset(ccp(offSetX, 0), true);
        -- end
    end
    self.touchBegin = nil
end

function SoldierScrollHView:NextAni(_time)
    -- print("SoldierScrollHView:NextAni")
    local dic = CCDictionary:create();
    dic:setObject(CCString:create(tostring(self.m_dic.m_index)), "m_index");
    dic:setObject(CCString:create(tostring(self.m_dic.Toright)), "Toright");
    CCSafeNotificationCenter:call("postNotification",SKILL_MSG_CHANGE, dic);
end

function SoldierScrollHView:scrollViewDidScroll(view)
end

function SoldierScrollHView:tableCellSizeForIndex(table, idx)
    if idx > #self.m_idData then
        return 0,0;
    end
    return 580, 300;
end

function SoldierScrollHView:cellSizeForTable(table)
    return 580, 300;
end

function SoldierScrollHView:tableCellAtIndex(table, idx)
    idx = idx + 1
    if(idx > #self.m_idData)then
        return nil;
    end
    local cell = table:dequeueCell();
    
    if(cell) then
        cell:setData(self.m_idData[idx],self.m_buildingid);
    else
        if self.m_isFort then
            cell = SoldierScrollFortCell:create(self.m_idData[idx],self.m_buildingid);
        else
            cell = SoldierScrollHCell:create(self.m_idData[idx],self.m_buildingid);
        end
    end
    return cell;
end

function SoldierScrollHView:numberOfCellsInTableView(table)
    local num = #self.m_idData;
    return num;
end

function SoldierScrollHView:freshYebiaoNodefun(batchnode, index)
    if(index <1 or index > #self.m_idData) then
        return;
    end
    batchnode:removeAllChildren(true);
    local interDis = 20;
    local num = #self.m_idData;
    num = math.floor(num / 2);
    local endNum = num-1
    if #self.m_idData%2 == 1 then -- 2019-10-21 hyp 修复节点位置错误
        endNum = num
    end
    for i = -num,endNum do
        local m_coorx = i*interDis + interDis/2;
        if (i+num == index-1) then
            local yebiao = CCLoadSprite:call("createSprite","fenye_da_toumingdu75%.png");
            yebiao:setPosition(ccp(m_coorx, 0));
            yebiao:setOpacity(200);
            batchnode:addChild(yebiao);
        else
            local yebiao = CCLoadSprite:call("createSprite","fenye_xiao_doumingdu30%.png");
            yebiao:setOpacity(75);
            yebiao:setPosition(ccp(m_coorx, 0));
            batchnode:addChild(yebiao);
        end
    end
end
-------------------------------------------------------------------------------------------------------
function SoldierScrollHCell:create(str,buildingid)
    local ret = SoldierScrollHCell.new()
    if ret:initView(str,buildingid) == false then
      return nil
    end
    -- print("SoldierScrollHCell create success!!!")
    return ret
end

function SoldierScrollHCell:initView(str,buildingid)
    self.m_id = str;
    self.m_buildingid = buildingid;

    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "SoldierScrollHCell1_v2025.ccbi"
    local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    
    self:addChild(tmpCCB)
    self:setContentSize(cc.size(580, 300));

    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        elseif event == "cleanup" then
            -- self:onCleanUp()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    
    -- local function touchHandle( eventType, x, y )
    --     if eventType == "began" then
    --         return self:onTouchBegan(x, y)
    --     elseif eventType == "moved" then
    --         return self:onTouchMove(x, y)
    --     else
    --         self:onTouchEnded(x, y)
    --     end
    -- end
    -- self:registerScriptTouchHandler(touchHandle)

    self:setData(self.m_id,self.m_buildingid);
    return true;
end

function SoldierScrollHCell:setData(str, buildingid)
    -- print("SoldierScrollHCell:setData")
    -- print("str, buildingid == ",str, buildingid)
    local m_info;
    self.m_buildingid = buildingid;
    self.curArmyId = str

    local armyInfo = GlobalData:call("getArmyInfoById", str)
    if armyInfo ~= nil then
        -- print("SoldierScrollHCell:setData")
        -- //属性显示
        self:soldierData(armyInfo);
    end

    if CCCommonUtilsForLua:call("isFunOpenByKey", "army_upgrade") and self:canShowArmyUpgrade(self.m_buildingid, armyInfo:getProperty("armyId"), armyInfo) then
        self.node_upgrade:setVisible(true)
    else
        self.node_upgrade:setVisible(false)
    end

end

function SoldierScrollHCell:canShowArmyUpgrade( buildId , nowArmyId, armyInfo)
    local free = armyInfo:getProperty("free")
	local march = armyInfo:getProperty("march")
    local total = free + march 
    if total <=0 then
        return false
    end

    --【Awen】查该兵种是否有Level_Up字段，1：不能升级
    local _isUp = CCCommonUtilsForLua:call("getPropByIdGroup","arms",nowArmyId,"Level_Up")
    if _isUp == '1' then
        return false
    end
    
    -- 从高到低遍历，找出能升级的最高等级士兵id
    -- 注意的是：p6兵不可以升级，但是这里并不需要特殊处理，因为普通造兵界面不存在p6兵（new_arms=1的兵），只有戒律大厅才可以造p6兵
    local buildInfo = FunBuildController:call("getInstance"):call("getFunbuildForLua",buildId);
    local open_arms = buildInfo:getProperty("open_arms")
    local armyIds = ArmyController:call("getInstance"):call("getCreateSoldierIds",open_arms,false)

    local buildingStarLv = buildInfo:getProperty("starNum")
    local buildingLevel = buildInfo:getProperty("level") + buildingStarLv
    local upgradeMaxId = 0;

    for index = #armyIds,1, -1 do
        local curIds = armyIds[index]
        local armyList = GlobalData:call("shared"):getProperty("armyList")
        local ainfo = armyList[curIds]
        if not ainfo:call("isNewArms") and not ainfo:call("isLocked",buildingLevel) then
            upgradeMaxId = curIds
        end
    end

    local maxLevel = tonumber(CCCommonUtilsForLua:call("getPropById", upgradeMaxId, "level"))
    local nowLevel = tonumber(CCCommonUtilsForLua:call("getPropById", nowArmyId, "level"))

    self.m_buildingLevel = buildingLevel
    self.m_openArms = open_arms

    if nil ~= maxLevel and nil ~= nowLevel and nowLevel < 13 and nowLevel < maxLevel then
        return true
    else
        return false
    end
end

function SoldierScrollHCell:soldierData(m_pInfo)
    if(m_pInfo == nil)then
        return;
    end
    -- /*各项属性*/
    self.m_fightTxt:setString((getLang("105034")..": "));
    -- print("power == "..m_pInfo:getProperty("power"))
    local powerStr = string.format("%.1f",tonumber(m_pInfo:getProperty("power")))--CCString:createWithFormat("%.1f",m_pInfo:getProperty("power"));
    self.m_fightValue:setString(powerStr);
    self.m_attackTxt:setString((getLang("103600")..": "));
    self.m_attackValue:setString(CC_CMDITOA(m_pInfo:getProperty("attack")));
    self.m_defTxt:setString((getLang("103601")..": "));
    self.m_defValue:setString(CC_CMDITOA( m_pInfo:getProperty("defence")));
    self.m_lifeTxt:setString((getLang("103605")..": "));
    self.m_lifeValue:setString(CC_CMDITOA( m_pInfo:getProperty("health")));
    self.m_speedTxt:setString((getLang("103602")..": "));
    self.m_speedValue:setString(CC_CMDITOA( m_pInfo:getProperty("speed")));
    self.m_weihtTxt:setString((getLang("103604")..": "));
    self.m_weihtValue:setString(CC_CMDITOA(math.floor(ArmyController:call("getInstance"):call("getLoad",m_pInfo))));
    self.m_rangeTxt:setString((getLang("103603")..": "));
    local range = m_pInfo:getProperty("range")/10;
    range = math.max(range, 1);
    self.m_rangeValue:setString(CC_CMDITOA(range));
    self.m_upkeepTxt:setString((getLang("103606")..": "));
    -- print("upkeep == "..m_pInfo:getProperty("upkeep"))
    self.m_upkeepValue:setString(string.format("%.2f",tonumber(m_pInfo:getProperty("upkeep"))))--(CCString:createWithFormat("%.2f", m_pInfo:getProperty("upkeep")):getCString());
    -- /*名称及星级*/
    self.m_soldierName:setString(m_pInfo:call("getName"));
    local armyId = m_pInfo:getProperty("armyId")
    
    local level  = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "arms", armyId, "level") or 0) 
    if  level < 13 then 
           self:soldierStarShow(m_pInfo);
    else 
          self.m_starlvNode:setVisible(false);
    end 
 
    -- /*头像加载*/
    self:soldierIconShow(m_pInfo);
end

function SoldierScrollHCell:onUpgradeButtonClick()
    local dict = CCDictionary:create()
    dict:setObject(CCInteger:create(self.m_buildingLevel), "m_buildingLevel")
    dict:setObject(CCString:create(self.m_openArms), "m_openArms")
    dict:setObject(CCString:create(self.curArmyId), "armyId")
    CCSafeNotificationCenter:call("postNotification", "armyUpgrade_click", dict)
end

function SoldierScrollHCell:soldierStarShow(m_pInfo)
    if (m_pInfo == nil) then
        return;
    end
    local info = FunBuildController:call("getInstance"):call("getFunbuildForLua",self.m_buildingid);
    if(info:getProperty("starNum") >= 1)then
        self.m_starlvNode:setVisible(true);
        self.m_starlvbel:setString(tostring(info:getProperty("starNum")));
        return;
    end
    self.m_starlvNode:setVisible(false);
    return;
end

function SoldierScrollHCell:soldierIconShow(m_pInfo)
    if (m_pInfo == nil) then
        return;
    end
    self.m_iconSp:setDisplayFrame(CCLoadSprite:call("loadResource",m_pInfo:call("getBodyIcon")));

    local armyId = m_pInfo:getProperty("armyId")
    local newArmy = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","arms",armyId,"new_arms"))
    if newArmy > 0 then
        if armyId == "107110" then
            self.m_iconSp:setScale(0.3)
        elseif newArmy == 2 then
            self.m_iconSp:setScale(0.4)
        else
            self.m_iconSp:setScale(0.48)
        end
    end
end

function SoldierScrollHCell:onEnter()
    self:call("setTouchEnabled",false);
    self:call("setSwallowsTouches",false);
end

function SoldierScrollHCell:onExit()
    self:call("setTouchEnabled",false);
end

function SoldierScrollHCell:onTouchBegan(x,y)
    return false;
end

function SoldierScrollHCell:onTouchEnded(x,y)
   
end

function SoldierScrollHCell:onTouchMoved(x,y)
    
end
-------------------------------------------------------------------------------------------------------
TipsNewView = class("TipsNewView", function() return PopupBaseView:call("create") end)
TipsNewView.__index = TipsNewView

function TipsNewView:create(title, msg, buildId, nextlv, align, titleFontSize, infoFontSize)
    local ret = TipsNewView.new()
    if ret:initView(title, msg, buildId, nextlv, align, titleFontSize, infoFontSize) == false then
      return nil
    end
    return ret
end

function TipsNewView:initView(title, msg, buildId, nextlv, align, titleFontSize, infoFontSize)
    if self:init(true,0) == false then
        return false
    end
    if buildId == nil then
        buildId = 0
    end
    if nextlv == nil then
        nextlv = ""
    end
    if align == nil then
        align = cc.TEXT_ALIGNMENT_CENTER
    end
    if titleFontSize == nil then
        titleFontSize = 0
    end
    if infoFontSize == nil then
        infoFontSize = 0
    end
    self:setHDPanelFlag(true)

    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "TipsNewView_v2025.ccbi"
    local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(tmpCCB)

    local size = getWinSize()
    self:setContentSize(size);
    
    -- //160113=将在荣耀{0}精通更高等级的{0}
    local m_buildInfo = FunBuildController:call("getInstance"):call("getFunbuildForLua",buildId);
    local msgnext = "";
    if tonumber(nextlv) ~= 0 then
        msgnext = _lang_2("160113",nextlv,title);
    else
        msgnext = getLang("160115");--//此技能已是最高等级
    end
    if (titleFontSize > FLT_MIN) then
        self.m_titleLabel:setFontSize(titleFontSize);
    end
    if (titleFontSize > FLT_MIN) then
        self.m_msgLabel:setFontSize(infoFontSize);
        self.m_msgLabel:setFontSize(infoFontSize);
    end
    self.m_titleLabel:setAlignment(align);
    self.m_titleLabel:setString(title);
    self.m_msgLabel:setAlignment(align);
    self.m_msgLabel:setString(msg);
    self.m_msgnext:setAlignment(align);
    self.m_msgnext:setString(msgnext);
    
    local titleHight = self.m_titleLabel:getContentSize().height * self.m_titleLabel:getScaleY();
    local msgHeight = self.m_msgLabel:getContentSize().height * self.m_msgLabel:getScaleY();
    if msgHeight < 100 then
        msgHeight = 100
    end
    local msgnextheight = self.m_msgnext:getContentSize().height * self.m_msgnext:getScaleY();

    if (m_buildInfo:getProperty("level") >= 30) then
        if CCCommonUtilsForLua:call("isIosAndroidPad") then
            self.m_buildBG:setContentSize(cc.size(self.m_buildBG:getContentSize().width, titleHight+msgHeight+msgnextheight+120));
            self.m_buildBG1:setContentSize(cc.size(self.m_buildBG1:getContentSize().width, titleHight+msgHeight+msgnextheight+120));
        else
            self.m_buildBG:setContentSize(cc.size(self.m_buildBG:getContentSize().width, titleHight+msgHeight+msgnextheight+70));
            self.m_buildBG1:setContentSize(cc.size(self.m_buildBG1:getContentSize().width, titleHight+msgHeight+msgnextheight+70));
        end
    else
        if CCCommonUtilsForLua:call("isIosAndroidPad") then
            self.m_buildBG:setContentSize(cc.size(self.m_buildBG:getContentSize().width, titleHight+msgHeight+120));
            self.m_buildBG1:setContentSize(cc.size(self.m_buildBG1:getContentSize().width, titleHight+msgHeight+120));
        else
            self.m_buildBG:setContentSize(cc.size(self.m_buildBG:getContentSize().width, titleHight+msgHeight+70));
            self.m_buildBG1:setContentSize(cc.size(self.m_buildBG1:getContentSize().width, titleHight+msgHeight+70));
        end
    end
    local bgSize = self.m_buildBG:getContentSize();
    local bgPointX,bgPointY = self.m_buildBG:getPosition();
    local bgPoint = ccp(bgPointX,bgPointY)
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        self.m_titleLabel:setPositionY(bgPoint.y + bgSize.height/2 - titleHight/2 - 40);
        self.m_buildBG2:setPositionY(self.m_titleLabel:getPositionY() - titleHight/2 - 10);
        self.m_msgLabel:setPositionY(self.m_titleLabel:getPositionY() - titleHight/2 - msgHeight/2 - 20);
        if (m_buildInfo:getProperty("level") >= 30) then
            self.m_msgnext:setVisible(true);
            self.m_msgnext:setPositionY(self.m_titleLabel:getPositionY() - titleHight/2 - msgHeight/2 - msgnextheight/2- 100);
        else
            self.m_msgnext:setVisible(false);
        end
    else
        self.m_titleLabel:setPositionY(bgPoint.y + bgSize.height/2 - titleHight/2 - 30);
        self.m_buildBG2:setPositionY(self.m_titleLabel:getPositionY() - titleHight/2 - 5);
        self.m_msgLabel:setPositionY(self.m_titleLabel:getPositionY() - titleHight/2 - msgHeight/2 - 10);
        if (m_buildInfo:getProperty("level") >= 30) then
            self.m_msgnext:setVisible(true);
            self.m_msgnext:setPositionY(self.m_titleLabel:getPositionY() - titleHight/2 - msgHeight/2 -msgnextheight/2- 50);
        else
            self.m_msgnext:setVisible(false);
        end
    end
    
    -- self->setModelLayerTouchCallback([&](cocos2d::CCTouch *pTouch){
    --     if (!isTouchInside(m_buildBG, pTouch)) {
    --         this->onClickCloseBtn(NULL, Control::EventType::TOUCH_DOWN);
    --     }
    -- });
    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        elseif event == "cleanup" then
            
        end
    end
    self:registerScriptHandler(onNodeEvent)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)

    return true;
end

function TipsNewView:onEnter()
    self:call("setTouchEnabled",true)
end

function TipsNewView:onExit()
    
end

function TipsNewView:onTouchBegan(x,y)
    -- print("TipsNewView:onTouchBegan")
    if not touchInside(self.m_buildBG,x,y) then
        self:onClickCloseBtn()
    end
    return true
end

function TipsNewView:onTouchEnded(x,y)
    
end

function TipsNewView:onClickCloseBtn()
    PopupViewController:call("getInstance"):call("removePopupView",self);
end

------------------------------------------------------------
function SoldierScrollFortCell:create(str,buildingid)
    local ret = SoldierScrollFortCell.new()
    if ret:initView(str,buildingid) == false then
      return nil
    end
    -- print("SoldierScrollFortCell create success!!!")
    return ret
end

function SoldierScrollFortCell:initView(str,buildingid)
    self.m_id = str;
    self.m_buildingid = buildingid;

    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "SoldierScrollFortCell1_v2025.ccbi"
    local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    
    self:addChild(tmpCCB)
    self:setContentSize(cc.size(580, 300));
    
    local particleName = "WeaponsFire_Wood"
    for i=2,6 do
        local get_particle_name =string.format("%s_%d",particleName,i)
        local particle = ParticleController:call("createParticle",get_particle_name)
        self.m_particleNode:addChild(particle)
    end

    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        elseif event == "cleanup" then
            -- self:onCleanUp()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    
    -- local function touchHandle( eventType, x, y )
    --     if eventType == "began" then
    --         return self:onTouchBegan(x, y)
    --     elseif eventType == "moved" then
    --         return self:onTouchMove(x, y)
    --     else
    --         self:onTouchEnded(x, y)
    --     end
    -- end
    -- self:registerScriptTouchHandler(touchHandle)

    self:setData(self.m_id,self.m_buildingid);
    return true;
end

function SoldierScrollFortCell:setData(str, buildingid)
    -- print("SoldierScrollFortCell:setData")
    -- print("str, buildingid == ",str, buildingid)
    local m_info;
    self.m_buildingid = buildingid;
    self.curArmyId = str

    local armyInfo = GlobalData:call("getArmyFortInfoById", str)
    if armyInfo ~= nil then
        -- print("SoldierScrollFortCell:setData")
        -- //属性显示
        self:soldierData(armyInfo);
    end

    if CCCommonUtilsForLua:call("isFunOpenByKey", "army_upgrade") and self:canShowArmyUpgrade(self.m_buildingid, armyInfo:getProperty("armyId"), armyInfo) then
        self.node_upgrade:setVisible(true)
    else
        self.node_upgrade:setVisible(false)
    end

end

function SoldierScrollFortCell:canShowArmyUpgrade( buildId , nowArmyId, armyInfo)
    local free = armyInfo:getProperty("free")
	local march = armyInfo:getProperty("march")
    local total = free + march 
    if total <=0 then
        return false
    end

    --【Awen】查该兵种是否有Level_Up字段，1：不能升级
    local _isUp = CCCommonUtilsForLua:call("getPropByIdGroup","arms",nowArmyId,"Level_Up")
    if _isUp == '1' then
        return false
    end
    
    -- 从高到低遍历，找出能升级的最高等级士兵id
    -- 注意的是：p6兵不可以升级，但是这里并不需要特殊处理，因为普通造兵界面不存在p6兵（new_arms=1的兵），只有戒律大厅才可以造p6兵
    local buildInfo = FunBuildController:call("getInstance"):call("getFunbuildForLua",buildId);
    local open_arms = buildInfo:getProperty("open_arms")
    local armyIds = ArmyController:call("getInstance"):call("getCreateSoldierIds",open_arms,false)

    local buildingStarLv = buildInfo:getProperty("starNum")
    local buildingLevel = buildInfo:getProperty("level") + buildingStarLv
    local upgradeMaxId = 0;

    for index = #armyIds,1, -1 do
        local curIds = armyIds[index]
        local armyList = GlobalData:call("shared"):getProperty("armyList")
        local ainfo = armyList[curIds]
        if not ainfo:call("isNewArms") and not ainfo:call("isLocked",buildingLevel) then
            upgradeMaxId = curIds
        end
    end

    local maxLevel = tonumber(CCCommonUtilsForLua:call("getPropById", upgradeMaxId, "level"))
    local nowLevel = tonumber(CCCommonUtilsForLua:call("getPropById", nowArmyId, "level"))

    self.m_buildingLevel = buildingLevel
    self.m_openArms = open_arms

    if nil ~= maxLevel and nil ~= nowLevel and nowLevel < 13 and nowLevel < maxLevel then
        return true
    else
        return false
    end
end

function SoldierScrollFortCell:soldierData(m_pInfo)
    if(m_pInfo == nil)then
        return;
    end
    -- /*各项属性*/
    self.m_fightTxt:setString((getLang("105034")..": "));
    -- print("power == "..m_pInfo:getProperty("power"))
    local powerStr = string.format("%.1f",tonumber(m_pInfo:getProperty("power")))--CCString:createWithFormat("%.1f",m_pInfo:getProperty("power"));
    self.m_fightValue:setString(powerStr);
    self.m_attackTxt:setString((getLang("103600")..": "));
    self.m_attackValue:setString(CC_CMDITOA(m_pInfo:getProperty("attack")));
    -- self.m_defTxt:setString((getLang("103601")..": "));
    -- self.m_defValue:setString(CC_CMDITOA( m_pInfo:getProperty("defence")));
    -- self.m_lifeTxt:setString((getLang("103605")..": "));
    -- self.m_lifeValue:setString(CC_CMDITOA( m_pInfo:getProperty("health")));
    -- self.m_speedTxt:setString((getLang("103602")..": "));
    -- self.m_speedValue:setString(CC_CMDITOA( m_pInfo:getProperty("speed")));
    -- self.m_weihtTxt:setString((getLang("103604")..": "));
    -- self.m_weihtValue:setString(CC_CMDITOA(math.floor(ArmyController:call("getInstance"):call("getLoad",m_pInfo))));
    self.m_rangeTxt:setString((getLang("103603")..": "));
    local range = m_pInfo:getProperty("range")/10;
    range = math.max(range, 1);
    self.m_rangeValue:setString(CC_CMDITOA(range));
    -- self.m_upkeepTxt:setString((getLang("103606")..": "));
    -- -- print("upkeep == "..m_pInfo:getProperty("upkeep"))
    -- self.m_upkeepValue:setString(string.format("%.2f",tonumber(m_pInfo:getProperty("upkeep"))))--(CCString:createWithFormat("%.2f", m_pInfo:getProperty("upkeep")):getCString());
    -- /*名称及星级*/
    self.m_soldierName:setString(m_pInfo:call("getName"));
   
    self:soldierStarShow(m_pInfo);
    -- /*头像加载*/
    self:soldierIconShow(m_pInfo);
end

function SoldierScrollFortCell:onUpgradeButtonClick()
    local dict = CCDictionary:create()
    dict:setObject(CCInteger:create(self.m_buildingLevel), "m_buildingLevel")
    dict:setObject(CCString:create(self.m_openArms), "m_openArms")
    dict:setObject(CCString:create(self.curArmyId), "armyId")
    CCSafeNotificationCenter:call("postNotification", "armyUpgrade_click", dict)
end

function SoldierScrollFortCell:soldierStarShow(m_pInfo)
    if (m_pInfo == nil) then
        return;
    end
    local info = FunBuildController:call("getInstance"):call("getFunbuildForLua",self.m_buildingid);
    if(info:getProperty("starNum") >= 1)then
        self.m_starlvNode:setVisible(true);
        self.m_starlvbel:setString(tostring(info:getProperty("starNum")));
        return;
    end
    self.m_starlvNode:setVisible(false);
    return;
end

function SoldierScrollFortCell:soldierIconShow(m_pInfo)
    if (m_pInfo == nil) then
        return;
    end
    self.m_iconSp:setDisplayFrame(CCLoadSprite:call("loadResource",m_pInfo:call("getBodyIcon")));

    local armyId = m_pInfo:getProperty("armyId")
    local newArmy = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","arms",armyId,"new_arms"))
    -- if newArmy > 0 then
    --     if armyId == "107110" then
    --         self.m_iconSp:setScale(0.3)
    --     elseif newArmy == 2 then
    --         self.m_iconSp:setScale(0.4)
    --     else
    --         self.m_iconSp:setScale(0.48)
    --     end
    -- end
end

function SoldierScrollFortCell:onEnter()
    self:call("setTouchEnabled",false);
    self:call("setSwallowsTouches",false);
end

function SoldierScrollFortCell:onExit()
    self:call("setTouchEnabled",false);
end

function SoldierScrollFortCell:onTouchBegan(x,y)
    return false;
end

function SoldierScrollFortCell:onTouchEnded(x,y)
   
end

function SoldierScrollFortCell:onTouchMoved(x,y)
    
end