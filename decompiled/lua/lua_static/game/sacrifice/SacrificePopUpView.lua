--@author: mm
--@date: 2017-01-12

--pre decl
-- local Drequire = Drequire
-- local Dprint = Dprint

-- local math = math
-- local cc = cc
-- local isTouchInside = isTouchInside
-- local CC_CMDITOA = CC_CMDITOA 
-- local CC_ITOA = CC_ITOA
local CCCommonUtils = CCCommonUtilsForLua
-- local _lang = _lang
-- local _lang_1 = _lang_1
-- local _lang_2 = _lang_2
-- local CCLoadSprite = CCLoadSprite
-- local ipairs = ipairs
-- local pairs = pairs
-- local table = table
-- local string = string
-- local GlobalData = GlobalData
-- local GameController = GameController
-- local ParticleController = ParticleController
-- local EquipmentController = EquipmentController
-- local PopupViewController = PopupViewController
-- local ActivityController = ActivityController

local SacrificeCell = Drequire("game.sacrifice.SacrificeCell")

local sacrificeScale = 1.0

--const
local Sacrifice_Cell_Height = 230
local Sacrifice_Cell_HD_Height = 450
local USE_TOOL_WISH = "use.tool.wish"
local SACRIFICE_GET = "user.pray.info"
local SACRIFICE_BUY = "user.pray"
local MSG_TOOL_CHANGE = "msg.tool.change"
local MSG_REFREASH_TOOL_DATA = "msg_refreash_tool_data"

--class
local SacrificePopUpView = class("SacrificePopUpView",
    function()
        return PopupBaseView:create()
    end
)

--fields
SacrificePopUpView.m_desTouchNode = nil --CCSafeObject<Node> 
SacrificePopUpView.m_totalNode = nil --CCSafeObject<CCNode>  
SacrificePopUpView.m_bgNode = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_infoList = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_battlePicNode = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_buildBG = nil --CCSafeObject<CCScale9Sprite> 
SacrificePopUpView.m_desText = nil --CCSafeObject<CCLabelIF> 
SacrificePopUpView.m_tipBtn = nil --CCSafeObject<CCControlButton> 

SacrificePopUpView.m_parNode1 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode2 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode3 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode4 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode5 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode6 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode7 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode8 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode9 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode10 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode11 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode12 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode13 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode14 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode15 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode16 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode17 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode18 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode19 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode20 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode21 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode22 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode23 = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_parNode24 = nil --CCSafeObject<CCNode> 

SacrificePopUpView.m_middleRewardNode = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_hintNode = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_dropNode = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_getNumNode = nil --CCSafeObject<CCNode> 
SacrificePopUpView.m_getNumText = nil --CCSafeObject<CCLabelBMFont> 
SacrificePopUpView.m_HintSpr = nil --CCSafeObject<CCLabelIFBMFont> 
SacrificePopUpView.m_data = nil --CCSafeObject<CCArray>

SacrificePopUpView.m_tabView = nil --CCSafeObject<CCTableView> 
SacrificePopUpView.m_hint = 0 --int 
SacrificePopUpView.m_num = 0 --int 
SacrificePopUpView.m_resource = 0 --int 
SacrificePopUpView.m_isInit = false --bool 

--functions
function SacrificePopUpView:create() --view|void
    local view = SacrificePopUpView.new()
    if view:initView() == false then
        return nil
    end
    return view
end

function SacrificePopUpView:ctor()
    self.fortuneColor = -1
    self.multiple = 0
    self.multipleType = {1,1,1,1,1}
    
end

function SacrificePopUpView:initView()
	if FunOpenController:isUnlock("fun_wish", true) == false then
		return false
	end
    if self:init(true, 6) == false then
        Dprint("SacrificePopUpView init error")
        return false
    end

    self:setIsHDPanel(true)
    self.m_isInit = true
    CCLoadSprite:doResourceByCommonIndex(8, true)
    CCLoadSprite:doResourceByCommonIndex(7, true)
    CCLoadSprite:doResourceByCommonIndex(6, true)
    CCLoadSprite:doResourceByCommonIndex(310, true)

    --读取ccbi
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "SacrificeCCB_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("SacrificePopUpView loadccb error")
        return false
    else
        Dprint("SacrificePopUpView loadccb done")
    end

    self.ccbNode = nodeccb
    self:addChild(nodeccb)

    local isIosAndroidPad = CCCommonUtils:isIosAndroidPad()

    if (isIosAndroidPad) then
        self:setContentSize(cc.Director:sharedDirector():getIFWinSize())
    else
        self:setContentSize(nodeccb:getContentSize())
    end
    
    if (not isIosAndroidPad) then
        local preHeight = self.m_buildBG:getContentSize().height
        self:changeBGHeight(self.m_buildBG)
        local dh = self.m_buildBG:getContentSize().height - preHeight
        self.m_infoList:setContentSize(cc.size(self.m_infoList:getContentSize().width, self.m_infoList:getContentSize().height + dh))
        
        local battlePic = CCLoadSprite:createSprite("The-fountain_tupian.png")
        self.m_battlePicNode:addChild(battlePic)
    end

    self.m_data = {}
    self.m_tabView = cc.TableView:create(self.m_infoList:getContentSize())
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    -- self.m_tabView:setTouchPriority(Touch_Default)
    
    self.m_infoList:addChild(self.m_tabView)
    local count = (self.m_buildBG:getContentSize().height) / 100 + 2
    for i = 0, count - 1, 1 do
        local pic = CCLoadSprite:createSprite("technology_09.png")
        if (isIosAndroidPad) then
            pic:setScaleX(2.51)
        end
        pic:setPositionY(-i * 100)
        self.m_bgNode:addChild(pic)
    end
    --改动node->bmfont
    self.m_getNumText:setFntFile("pve_fnt_boss.fnt")
    self.m_getNumText:setVisible(false)
    self:addCommonAnim()
    self:getData()
    sacrificeScale = self.m_totalNode:getScale()

    registerNodeEventHandler(self)
    registerTouchHandler(self)
    registerTableViewHandler(self, self.m_tabView)


    return true
end

--//首次打开面板引导
function SacrificePopUpView:getGuideNode() --Node*|
    local listArr = self.m_tabView:getContainer():getChildren()

    local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
    local lWood = resourceInfo:getProperty("lWood")
    local lFood = resourceInfo:getProperty("lFood")
    for k, child in ipairs(listArr) do
        local cell = child --SacrificeCell
        if cell then
            if (lWood > lFood) then
                return cell.m_cellNode:getChildByTag(100)
            else
                return cell.m_cellNode:getChildByTag(100)
            end
        end
    end
    return nil
end

function SacrificePopUpView:getData()
    GameController:call("getInstance"):call("showWaitInterface")
    local SacrificeGetCommand = Drequire("game.command.SacrificeGetCommand")
    local cmd = SacrificeGetCommand:create()
    cmd:sendAndRelease()
end

function SacrificePopUpView:refresh(p) --void|ref*
    local isIosAndroidPad = CCCommonUtils:isIosAndroidPad()
    local info = GlobalData:call("shared"):getProperty("sacrificeInfo") --SacrificeInfo&
    if(self.m_isInit and info:getProperty("isFirstFree")==1) then
        local size = cc.Director:sharedDirector():getIFWinSize()
        local dy = 0
        if (isIosAndroidPad) then
            dy = size.height-1400
        else
            dy = size.height-700
        end
        self.m_isInit = false
        --c跳转
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("TipsGuideView"), "name")
        dict:setObject(CCString:create(_lang("102330")), "msg")
        dict:setObject(CCInteger:create(math.floor(tonumber(dy))), "dy")
        dict:setObject(CCInteger:create(cc.TEXT_ALIGNMENT_CENTER), "align")
        LuaController:call("openPopViewInLua", dict)
        -- PopupViewController:addPopupView(TipsGuideView:create(_lang("102330"),size.height-1400))
    end

    self:refreshMultiple(p)
    
    local bInit = false
    if (table.nums(self.m_data) > 0) then
        bInit = true
    end
    self.m_data = nil
    self.m_data = {}
    table.insert(self.m_data, 0)
    table.insert(self.m_data, 1)

    if (info:getProperty("isSteelOpen")==true) then
        table.insert(self.m_data, 2)
    end
    local count = table.nums(self.m_data)
    local needH = count * Sacrifice_Cell_Height
    if (isIosAndroidPad) then
        needH = count * Sacrifice_Cell_HD_Height
    end
    if(self.m_infoList:getContentSize().height < needH) then
        self.m_tabView:setTouchEnabled(true)
    else
        bInit = false
        self.m_tabView:setTouchEnabled(false)
    end
    
    local tabOffset = self.m_tabView:getContentOffset()
    self.m_tabView:reloadData()
    if (bInit) then
        self.m_tabView:setContentOffset(tabOffset)
    end
    local des = ""
    if (info:call("canPray")) then
        local leftFree = info:call("getLeftFreeCount")
        if (leftFree>0) then
            des = _lang("102324") .. ":" .. CC_CMDITOA(leftFree)
        else
            local todayleft = info:call("getMaxAllCount") - info:call("getLeftCount")
            todayleft = todayleft > 0 and todayleft or 0
            des = _lang_1("102514", CC_ITOA(todayleft))
        end
    else
        des = _lang("102325")
        -- if (isIosAndroidPad) then
        --     self.m_desText:setSystemFontSize(45)
        -- else
        --     self.m_desText:setSystemFontSize(24)
        -- end
        -- local leftFree = info:call("getLeftFreeCount")
        -- if (leftFree > 0) then
        --     local function laFunc()
        --         self:showNextTip()
        --     end
        --     local seq = cc.Sequence:create(cc.FadeIn:create(0.5),cc.DelayTime:create(5),cc.FadeOut:create(0.5),cc.CallFunc:create(laFunc))
        --     self.m_desText:setAnchorPoint(cc.p(0.5, 0.5))
        --     self.m_desText:setString(des)
        --     self.m_desText:runAction(seq)
        --     return
        -- end
    end
    self.m_desText:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_desText:setString(des)
    GameController:call("getInstance"):call("removeWaitInterface")
end

function SacrificePopUpView:showNextTip()
    local des = ""
    local text = self.m_desText:getString()
    if ( text == _lang("102325") ) then
        local info = GlobalData:call("shared"):getProperty("sacrificeInfo")
        local leftFree = info:call("getLeftFreeCount")
        if (leftFree > 0) then
            des = _lang("102324") .. ":" .. CC_CMDITOA(leftFree)
        end
    else
        des = _lang("102325")
    end
    if( string.len(des) > 0 ) then
        self.m_desText:setString(des)
        local function laFunc()
            self:showNextTip()
        end
        local seq = cc.Sequence:create(cc.FadeIn:create(0.5),cc.DelayTime:create(5),cc.FadeOut:create(0.5),cc.CallFunc:create(laFunc))
        self.m_desText:runAction(seq)
    end
end

function SacrificePopUpView:refreshMultiple(p, showAni)
   
    if p and p.objectForKey and p:objectForKey("multiple") then
        if p:objectForKey("color") then
            local fortuneColor = p:valueForKey("color"):getCString()
            self.fortuneColor = atoi(fortuneColor)
            local color = getRGBByQuality(atoi(fortuneColor) + 1)
            self.m_fortuneTxt:setColor(color)
        end

        local multiple = p:objectForKey("multiple"):getCString()
        self.multiple = atoi(multiple)
        --添加的随机几种 运势
        local multipleTypeStr =  p:objectForKey("multResTypes") and p:objectForKey("multResTypes"):getCString() or ""
        if multipleTypeStr ~= "" then
            self.multipleType = {1,1,1,1,1}
            local data = string.split(multipleTypeStr,";")
           
            for i=1,#data do
                local id = tonumber(data[i])+1
               self.multipleType[id] = self.multiple              
            end
            
        else
            for i=1,#self.multipleType do
                self.multipleType[i] =   self.multiple        
            end
          
           
        end       
        
        if atoi(multiple) > 1 then
            self.m_fortuneTxt:setString(getLang("5602021", tostring(multiple)))
            self.m_fortuneTxt:setVisible(true)
        end
       
        local resource = p:objectForKey("resource") and tonumber(p:objectForKey("resource"):getCString()) or 0 
        showAni = self.multipleType[resource + 1] > 1
        if showAni then self:playHintAni(self.multipleType[resource + 1], true) end
    -- else
    --     self.m_fortuneTxt:setVisible(false)
    end
end

function SacrificePopUpView:refreashData(obj) --void|ref*
    local dict = tolua.cast(obj, "CCDictionary")
    self.m_num = dict:valueForKey("num"):intValue()
    self.m_hint = dict:valueForKey("hint"):intValue()
    self.m_resource = dict:valueForKey("resource"):intValue()
    self:addRewardPoolAnim()
    self.m_getNumText:stopAllActions()
    self.m_getNumText:setVisible(true)
    local isIosAndroidPad = CCCommonUtils:isIosAndroidPad()
    if (isIosAndroidPad) then
        self.m_getNumText:setScale(0.2)
    else
        self.m_getNumText:setScale(0.1)
    end
    --改动node->bmfont
    self.m_getNumText:setString(CC_CMDITOA(self.m_num))
    self.m_getNumText:setOpacity(255)
    local function laFunc()
        self:GetNumAnimEnd()
    end
    local funcall = cc.CallFunc:create(laFunc)
    local delatTime = cc.DelayTime:create(0.65)

    if (isIosAndroidPad) then
        local iconRotate3 = cc.ScaleTo:create(0.2, 2.4)
        local iconRotate4 = cc.EaseSineIn:create(iconRotate3)
        local action = cc.Sequence:create(iconRotate4)
        self.m_getNumText:runAction(cc.Sequence:create(action, delatTime, funcall))
    else
        local iconRotate3 = cc.ScaleTo:create(0.2, 1.2)
        local iconRotate4 = cc.EaseSineIn:create(iconRotate3)
        local action = cc.Sequence:create(iconRotate4)
        self.m_getNumText:runAction(cc.Sequence:create(action, delatTime, funcall))
    end
   
    self.m_getNumNode:removeAllChildren()
    for i = 6, 10 - 1, 1 do
        local path = "WishPoolReward_" .. CC_ITOA(i)
        local particle = ParticleController:call("createParticle",path)
        self.m_getNumNode:addChild(particle)
    end
    
    self.m_hintNode:removeAllChildren()
    -- self.m_HintSpr = nil
    if self.m_hint > 1 then
        -- local numStr = "X2"
        -- local hintPath = "scrifice_hint_2.png"
        -- if(self.m_hint==5) then
        --     numStr = "X5"
        --     hintPath = "scrifice_hint_5.png"
        -- elseif(self.m_hint==10) then
        --     numStr = "X10"
        --     hintPath = "scrifice_hint_10.png"
        -- end
    
        self:playHintAni(self.m_hint)
        -- self.m_HintSpr = cc.LabelBMFont:create(numStr, "pve_fnt_boss.fnt")
        -- if (self.m_HintSpr ~= nil) then
        --     self.m_hintNode:addChild(self.m_HintSpr)
        --     self.m_HintSpr:setOpacity(0)
        --     local delatTime1 = cc.DelayTime:create(0.25)
        --     local function laFunc()
        --         self:EndHintAnim1()
        --     end
        --     local funcall1= cc.CallFunc:create(laFunc)
        --     if (isIosAndroidPad) then
        --         self.m_HintSpr:setScale(10)
        --         self.m_HintSpr:runAction(cc.Sequence:create(delatTime1,funcall1))
        --     else
        --         self.m_HintSpr:setScale(5)
        --         self.m_HintSpr:runAction(cc.Sequence:create(delatTime1,funcall1))
        --     end
        -- end
    end

    self:refresh(nil)
    if (FBUtiliesInLua:call("fbIsLogin") and self.m_hint >= 5) then
        local key = "wishing_five"
        if (self.m_hint==10) then
            key = "wishing_ten"
        end
        local arr = CCArray:create()
        arr:addObject(CCString:create(CC_ITOA(self.m_hint)))
        ActivityController:call("getInstance"):call("facebookPostMethod", key, arr)
    end
end

function SacrificePopUpView:playHintAni(num, right)
    local isIosAndroidPad = CCCommonUtils:isIosAndroidPad()
    local hintSp = cc.LabelBMFont:create("X" .. tostring(num), "pve_fnt_boss.fnt")
    if hintSp then
        self.m_hintNode:addChild(hintSp)
        hintSp:setPositionY(right and 0 or 58)
        -- hintSp:setColor(right and cc.c3b(84, 255, 120) or cc.c3b(255, 255, 255))
        hintSp:setOpacity(0)
        local delatTime1 = cc.DelayTime:create(0.25)
        local function laFunc()
            self:EndHintAnim1(hintSp)
        end
        local funcall1= cc.CallFunc:create(laFunc)
        if isIosAndroidPad then
            hintSp:setScale(10)
            hintSp:runAction(cc.Sequence:create(delatTime1,funcall1))
        else
            hintSp:setScale(5)
            hintSp:runAction(cc.Sequence:create(delatTime1,funcall1))
        end
    end
end

function SacrificePopUpView:EndHintAnim1(hintSp)
    if hintSp then
        hintSp:stopAllActions()
        hintSp:setOpacity(255)
        local function laFunc()
            self:EndHintAnim(hintSp) 
        end
        local funcall1= cc.CallFunc:create(laFunc)
        local delatTime1 = cc.DelayTime:create(0.25) --CCActionInterval
        if CCCommonUtils:isIosAndroidPad() then
            local iconRotate1 = cc.ScaleTo:create(0.2, 2.0)
            hintSp:runAction(cc.Sequence:create(iconRotate1,delatTime1,funcall1))
        else
            local iconRotate1 = cc.ScaleTo:create(0.2, 1.0)
            hintSp:runAction(cc.Sequence:create(iconRotate1,delatTime1,funcall1))
        end
    end
end

function SacrificePopUpView:EndHintAnim(hintSp)
    local delatTime1 = cc.DelayTime:create(0.05)
    local function laFunc()
        self:addShakeAnim()
    end
    local funcall1= cc.CallFunc:create(laFunc)
    if hintSp then
        hintSp:stopAllActions()
        hintSp:runAction(cc.Sequence:create(delatTime1,funcall1,cc.FadeOut:create(0.1)))
    end

    if self.m_hint == 5 or self.m_hint == 10 then
        self:addScienceOutAnim()
        if self.m_hint == 10 then
            self:addLvUptAnim()
        end
        self.m_hint = 0
    end
end

function SacrificePopUpView:addScienceOutAnim()
    local tmpStart = "ScienceOut_"
    local count = 9
    for i = 1, count - 1, 1 do
        local particle = ParticleController:call("createParticle", tmpStart .. i)
        particle:setPositionX(20)
        self.m_hintNode:addChild(particle)
    end
end

function SacrificePopUpView:addLvUptAnim()
    local praticle = ParticleController:call("createParticle", "LevelUp_" .. "1")
    self.m_hintNode:addChild(praticle)
    for i = 3, 8 - 1, 1 do
        local praticle1 = ParticleController:call("createParticle", "LevelUp_" .. i)
        self.m_hintNode:addChild(praticle1)
    end
end

function SacrificePopUpView:GetNumAnimEnd()
    self.m_getNumText:runAction(cc.Sequence:create(cc.FadeOut:create(0.2),cc.Hide:create()))
    if (self.m_HintSpr ~= nil) then
        local fadeOut1 = cc.FadeOut:create(0.1)
        self.m_HintSpr:runAction(fadeOut1)
    end
end

function SacrificePopUpView:onTouchBegan(x, y)
    if (isTouchInside(self.m_desTouchNode, x, y)) then
        return true
    end
    return false
end

function SacrificePopUpView:onTouchEnded(x, y)
    if (isTouchInside(self.m_desTouchNode, x, y)) then
            local view = require("game.CommonPopup.UseToolView"):create(USE_TOOL_WISH, nil, "104306")
            PopupViewController:addPopupInView(view)
    end
end

function SacrificePopUpView:multipleCb(p)
    self:refreshMultiple(p, true)    
end

function SacrificePopUpView:onEnter()
    -- CCNode:onEnter()
    self:setTitleName("")

    local regObs = registerScriptObserver
    UIComponent:call("getInstance"):call("showPopupView", 6)
    regObs(self, self.refresh, SACRIFICE_GET)
    regObs(self, self.refreashData, SACRIFICE_BUY)
    regObs(self, self.refresh, MSG_TOOL_CHANGE)
    regObs(self, self.refresh, MSG_REFREASH_TOOL_DATA)
    regObs(self, self.multipleCb, "sacrifice_multiple")
    -- self:setTouchEnabled(true)
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)
    -- self:setSwallowsTouches(false) --无用
    self:refresh(nil)
end

function SacrificePopUpView:onExit()
    local unregObs = unregisterScriptObserver

    unregObs(self, SACRIFICE_GET)
    unregObs(self, SACRIFICE_BUY)
    unregObs(self, MSG_TOOL_CHANGE)
    unregObs(self, MSG_REFREASH_TOOL_DATA)
    unregObs(self, "sacrifice_multiple")
    self.m_desText:stopAllActions()
    -- PopupBaseView:onExit()
end

function SacrificePopUpView:addCommonAnim()
    local particleList = {
    "FountainUIBanner_0", "FountainUIBanner_2", "FountainUIBanner_3", "FountainUIBanner_1", --ui
    "FountainUIspring_0", "FountainUIspring_0", "FountainUIspring_0", "FountainUIspring_0", --up
    "FountainUIspring_1", "FountainUIspring_1", "FountainUIspring_1", "FountainUIspring_1", --mid1
    "FountainUIspring_2", "FountainUIspring_2", "FountainUIspring_3", --midleft
    "FountainUIspring_4", "FountainUIspring_4", "FountainUIspring_5", --midright
    "FountainUIspring_6", "FountainUIspring_6", "FountainUIspring_6", "FountainUIspring_6", "FountainUIspring_6", "FountainUIspring_6" --down
    }

    --like: self.m_parNodeXX:add(particle)
    for key, name in pairs(particleList) do
        local particle = ParticleController:call("createParticle", name)
        self["m_parNode" .. key]:addChild(particle)
    end
end

function SacrificePopUpView:addRewardPoolAnim()
    self.m_middleRewardNode:removeAllChildren()
    for i = 1, 6 - 1, 1 do
        local path = "WishPoolReward_" .. CC_ITOA(i)
        local particle = ParticleController:call("createParticle",path)
        self.m_middleRewardNode:addChild(particle)
    end
    self:addDropAnim()
end

function SacrificePopUpView:addDropAnim()
    local DropSacrificeAnim = Drequire("game.sacrifice.DropSacrificeAnim")
    local anim = DropSacrificeAnim:create(self.m_resource, self.m_hint)
    self.m_dropNode:addChild(anim)
    if (self.m_resource == WorldResourceType.Silver) then
        local show = CC_CMDITOA(self.m_num * self.m_hint)
        show = _lang_1("102364", show)
        CCCommonUtils:call("flyHintWithDefault", "", "", show)
        Dprint("SacrificePopUpView:addDropAnim show=",show)
        local ec = EquipmentController:call("getInstance")
        if (self.m_hint >= ec:getProperty("smithy_history_pary")) then --//许愿10倍记录
            local str = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("name") .. "|" .. "2" .. "|" .. CC_ITOA(self.m_num)
            Dprint("SacrificePopUpView:addDropAnim str=",str)
            ec:call("insertScrollInfo", str, true)
        end
    end
end

function SacrificePopUpView:addShakeAnim()
    self:stopAllActions()
    local iconRotate3 = cc.ScaleTo:create(0.1, sacrificeScale*1.03)
    local iconRotate4=  cc.EaseSineIn:create(iconRotate3)
    local iconRotate1 = cc.ScaleTo:create(0.1, sacrificeScale*1.0)
    local iconRotate2=  cc.EaseSineIn:create(iconRotate1)
    local action  =cc.Sequence:create(iconRotate4,iconRotate2)
    if (self.m_totalNode ~= nil) then
        self.m_totalNode:runAction(action)
    else
        self:runAction(action)
    end
end

function SacrificePopUpView:onTipBtnClick(pSender, pCCControlEvent)
    PopupViewController:addPopupView(TipsView:call("create",_lang("102327")))
end

function SacrificePopUpView:cellSizeForTable(tab)
    return 604, Sacrifice_Cell_Height
end

function SacrificePopUpView:tableCellAtIndex(tab, idx)
    if(idx >= #self.m_data) then
        return nil
    end
    -- CCInteger* id = dynamic_cast<CCInteger*>(self.m_data:objectAtIndex(idx))
    local id = self.m_data[idx + 1] --idx是0开始，id要+1取值。
 
    local cell = tab:dequeueCell()
    if cell ~= nil then
        cell:setData(id, self.multipleType, self.fortuneColor)
    else
        cell = SacrificeCell:create(id, self.multipleType, self.fortuneColor)
    end
    return cell
end

function SacrificePopUpView:numberOfCellsInTableView(tab)
    return #self.m_data
end


return SacrificePopUpView

