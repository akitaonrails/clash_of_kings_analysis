--@author: mm
--@date: 2016-11-28

--pre decl
-- local print = print
-- local math = math
local loprint = function(...)
    -- print(...)
end
-- local isTouchInside = isTouchInside
-- local CC_CMDITOA = CC_CMDITOA 
local CC_ITOA = tostring
-- local CCCommonUtilsForLua = CCCommonUtilsForLua
-- local _lang = _lang
-- local _lang_1 = _lang_1
-- local _lang_2 = _lang_2
--local tc = ToolController:call("getInstance")
--local ec = EquipmentController:call("getInstance")
--local gd = GlobalData:call("shared")
--local gc = GameController:call("getInstance")
-- local CCLoadSprite = CCLoadSprite
-- local WorldResourceType = WorldResourceType
-- local string = string
--local SoundController = SoundController
--local ParticleController = ParticleController

--const
local MSG_ALLIANCE_BUY_FAIL = "msg.alliance.buy.fail"

local MSG_BUY_CONFIRM_OK = "buy.confirm.ok"
local MSG_BUY_CONFIRM_OK_WITHOUT_TWEEN = "buy.confirm.ok.without.tween"

local Music_Sfx_UI_secret = "harvest_light" --神秘商人获取道具，迁城的音效

local BUILDINGVIEW_TAG = 5000
local YESNODLG_TAG = 5001

local r1_color = cc.c3b(236,220,170)
local r2_color = cc.c3b(236,220,170)
local r3_color = cc.c3b(66,156,224)
local r4_color = cc.c3b(177,101,33)

--class
local LongJingBuyView = class("LongJingBuyView",
    function()
        return PopupBaseView:create()
    end
)
local LongJingCtl = require('game.longjing.LongJingCtl')

--fields
LongJingBuyView.m_onYes = nil --cc.CallFuncO
LongJingBuyView.m_onClose = nil --cc.CallFunc
LongJingBuyView.m_startPos = cc.p(0, 0) --ccpoint
LongJingBuyView.m_effNodePos  = cc.p(0, 0) --ccpoint
LongJingBuyView.m_effNodeSize = cc.size(0, 0) --ccsize

LongJingBuyView.m_btnOk = nil --CCControlButton

LongJingBuyView.m_sprIconBG = nil --CCSprite

LongJingBuyView.m_costNode = nil --CCNode
LongJingBuyView.m_nodeIcon = nil
LongJingBuyView.m_subNode = nil
LongJingBuyView.m_sprBG = nil
LongJingBuyView.m_touchNode = nil

LongJingBuyView.m_lblDesc = nil --CCLabelIF
LongJingBuyView.m_limitLabel = nil
LongJingBuyView.m_lblTitle = nil
LongJingBuyView.m_costNum = nil

LongJingBuyView.m_desNum1 = nil
LongJingBuyView.m_desNum2 = nil
LongJingBuyView.m_desNum3 = nil
LongJingBuyView.m_desNum4 = nil
LongJingBuyView.m_desNum5 = nil
LongJingBuyView.m_desPara1 = nil
LongJingBuyView.m_desPara2 = nil
LongJingBuyView.m_desPara3 = nil
LongJingBuyView.m_desPara4 = nil
LongJingBuyView.m_desPara5 = nil

LongJingBuyView.m_para1Node = nil --CCNode
LongJingBuyView.m_para2Node = nil
LongJingBuyView.m_para3Node = nil
LongJingBuyView.m_para4Node = nil
LongJingBuyView.m_para5Node = nil

LongJingBuyView.m_price = 0 --int
LongJingBuyView.m_priceType = 0
LongJingBuyView.m_numAll = 1 --注意，并不是0
LongJingBuyView.m_numCurrent = 1 --注意，并不是0

LongJingBuyView.m_waitInterface = nil --WaitInterface

--functions
function LongJingBuyView:show(url, title, desc, price, color, func, startPos, priceType, cCount) --LongJingBuyView-char*/char*/char*/int/int/cc.CallFuncO/cc.point/int/long
    local dialog = LongJingBuyView.new()
    priceType = priceType or WorldResourceType.Gold
    cCount = cCount or 0
    dialog:initView(url,title,desc,price,color,priceType,cCount)
    dialog.m_numCurrent = 1
    dialog.m_onYes = func
    dialog.m_startPos = startPos
    PopupViewController:addPopupView(dialog, false)
    -- loprint("LongJingBuyView:show | url=", url, ", title=", title, ", desc=", desc)
    -- dialog:release()
    return dialog
end

-- function LongJingBuyView:create()
--     local view = LongJingBuyView.new()
--     if view:initView(param) == false then
--         return nil
--     end
--     return view
-- end

function LongJingBuyView:initView(url, title, desc, price, color, priceType, cCount) --bool-const char*/const char*/const char*/int/int/int/long
    if (not self:init(true)) then
        return false
    end

    self:setHDPanelFlag(true)
    CCLoadSprite:call("doResourceByCommonIndex", 11, true)

    -- setCleanFunction([](){
    --     CCLoadSprite:doResourceByCommonIndex(11, false)
    -- })

    local proxy = cc.CCBProxy:create()
    local ccbiURL = "LongJingBuyView_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("LongJingBuyView_Lua loadccb error")
        return false
    end

    self.ccbNode = nodeccb
    self:addChild(nodeccb)

    local size= getWinSize() --CCSize
    self:setContentSize(size)
    local maxWidth = self.m_subNode:getContentSize().width
    local maxHeight = self.m_subNode:getContentSize().height
    -- label可滑动，放在scrollview上
    local label = cc.Label:create() --CCLabelIf
    label:setDimensions(maxWidth, 0)
    label:setString(desc)
    label:setColor(cc.c3b(169, 132, 71))
    -- label:setFontSize(24)
    label:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)

    local isFlip = CCCommonUtilsForLua:call("isFlip")
    if isFlip then
        label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_RIGHT)
    end

    local totalHeight = label:getContentSize().height * label:getScaleY() --[[it's bug]]
    if(totalHeight > maxHeight) then
        local scroll = CCScrollView:create(cc.size(maxWidth, maxHeight))
        scroll:setContentSize(cc.size(maxWidth, totalHeight))
        scroll:addChild(label)

        self.m_subNode:addChild(scroll)

        scroll:setPosition(cc.p(0,0))
        scroll:setDirection(kCCScrollViewDirectionVertical)
        scroll:setAnchorPoint(cc.p(0, 0))
        scroll:setContentOffset(cc.p(0, maxHeight-totalHeight))

        if (isFlip) then
            label:setAnchorPoint(cc.p(1, 1))
            label:setPosition(cc.p(maxWidth,maxHeight))
        end
    else
        self.m_subNode:addChild(label)
        if (isFlip) then
            label:setAnchorPoint(cc.p(1, 1))
            label:setPosition(cc.p(maxWidth,maxHeight))
        else 
            label:setAnchorPoint(cc.p(0, 1))
            label:setPosition(cc.p(0,maxHeight))
        end
    end

    local iconSize = self.m_sprIconBG:getContentSize()
    iconSize.width = iconSize.width - 20
    iconSize.height = iconSize.height - 20
    local scale = 1.0 --float
    if (color>=0) then
        local picBG = CCLoadSprite:call( "createSprite", CCCommonUtilsForLua:call("getToolBgByColor",color) )
        local picSize = picBG:getContentSize()
        local scale = math.min(iconSize.width/picSize.width, iconSize.height/picSize.height)
        picBG:setScale(scale)
        self.m_nodeIcon:addChild(picBG)
        picBG:setPosition(self.m_sprIconBG:getPosition())
    end

    local pic = CCLoadSprite:call("createSprite", url, CCLoadSpriteType_GOODS)
    local picSize = pic:getContentSize()
    scale = math.min(iconSize.width/picSize.width,iconSize.height/picSize.height)
    pic:setScale(scale)
    self.m_nodeIcon:addChild(pic)
    pic:setPosition(self.m_sprIconBG:getPosition())
    self.m_lblTitle:setString(title)
    -- self.m_btnOk:setTouchPriority(1) --TODO: ??
    self.m_noticeLabel:setString("")
    
    self.m_costNode:removeAllChildren()
    if (priceType == -1) then
        local costIcon = CCLoadSprite:call("createSprite", "Contribution_icon1.png")
        costIcon:setScale(0.7)
        if (costIcon) then
            self.m_costNode:addChild(costIcon)
        end

        local isIosAndroidPad = CCCommonUtilsForLua:call("isIosAndroidPad")
        local dy = 14
        if isIosAndroidPad then
            dy = 24
        end

        self.m_costNode:setPositionY(self.m_costNode:getPositionY() - dy - 5)
        self.m_costNum:setPositionY(self.m_costNum:getPositionY() - dy)
        local btnLabel = cc.Label:create() --CCLabelIF
        btnLabel:setString(_lang("102148"))

        btnLabel:setColor(cc.WHITE)
        -- btnLabel:setFontSize(24)
        if (isIosAndroidPad) then
            -- btnLabel:setFontSize(48)
        end

        btnLabel:setAnchorPoint(cc.p(0.5, 0.5))
        btnLabel:setVerticalAlignment(VERTICAL_TEXT_ALIGNMENT_CENTER)
        btnLabel:setHorizontalAlignment(TEXT_ALIGNMENT_CENTER)
        self.m_costNode:getParent():addChild(btnLabel)
        btnLabel:setPositionY(btnLabel:getPositionY() + dy)
        btnLabel:setZOrder(1)
        self.m_costNode:setZOrder(2)
    elseif(priceType < WorldResourceType.WorldResource_Max) then
        local costIcon = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getResourceIconByType",priceType))
        if (costIcon) then
            self.m_costNode:addChild(costIcon)
        end
    else
        local picName = CCCommonUtilsForLua:getPropByIdGroup("goods",tostring(priceType), "icon") .. ".png"
        local frame1 = CCLoadSprite:call("createSprite", picName)
		CCCommonUtilsForLua:call("setSpriteMaxSize", frame1, 40, true)
		self.m_costNode:addChild(frame1)
    end
    
    self.m_sprBG:setVisible(false)
    
    self.m_price = price
    self.m_priceType = priceType
    
    self:setCostString()

    local function onNodeEvent(event)
        if event == "enter" then
            -- loprint("LongJingBuyView | onNodeEvent enter")
            self:onEnter()
        elseif event == "exit" then
            -- loprint("LongJingBuyView | onNodeEvent exit")
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    --触控系列
    local function onTouch(eventType, x, y)  
        if eventType == "began" then
            return self:onTouchBegan(x, y)  
        -- elseif eventType == "moved" then  
        --     return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end

    self:registerScriptTouchHandler(onTouch)

    self.m_desCount = 8

    self.m_desPara = self.m_desPara or {}
    self.m_desPara[1] = self.m_desPara1
    self.m_desPara[2] = self.m_desPara2
    self.m_desPara[3] = self.m_desPara3
    self.m_desPara[4] = self.m_desPara4
    self.m_desPara[5] = self.m_desPara5
    self.m_desPara[6] = self.m_desPara6
    self.m_desPara[7] = self.m_desPara7
    self.m_desPara[8] = self.m_desPara8

    self.m_desNum = self.m_desNum or {}
    self.m_desNum[1] = self.m_desNum1
    self.m_desNum[2] = self.m_desNum2
    self.m_desNum[3] = self.m_desNum3
    self.m_desNum[4] = self.m_desNum4
    self.m_desNum[5] = self.m_desNum5
    self.m_desNum[6] = self.m_desNum6
    self.m_desNum[7] = self.m_desNum7
    self.m_desNum[8] = self.m_desNum8

    self.m_paraNode = self.m_paraNode or {}
    self.m_paraNode[1] = self.m_para1Node
    self.m_paraNode[2] = self.m_para2Node
    self.m_paraNode[3] = self.m_para3Node
    self.m_paraNode[4] = self.m_para4Node
    self.m_paraNode[5] = self.m_para5Node
    self.m_paraNode[6] = self.m_para6Node
    self.m_paraNode[7] = self.m_para7Node
    self.m_paraNode[8] = self.m_para8Node

    return true
end

function LongJingBuyView:onEnter()
    -- CCNode:onEnter()
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)

    local t = self

    local removeWaitInterHandler = function () self:removeWaitInter() end
    local handler = t:registerHandler(removeWaitInterHandler)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, MSG_ALLIANCE_BUY_FAIL)

    local papa = self:getParent()
    if ( papa and papa:getChildByTag(BUILDINGVIEW_TAG) or papa:getChildByTag(YESNODLG_TAG) ) then
        --
    else
        self:setTag(YESNODLG_TAG)
    end
    self:showDialog()
end

function LongJingBuyView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_ALLIANCE_BUY_FAIL)
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_BUY_CONFIRM_OK_WITHOUT_TWEEN)
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_BUY_CONFIRM_OK)

    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", false)
   
    if (self.m_waitInterface) then
        self.m_waitInterface:call("remove")
        self.m_waitInterface = nil
    end
    -- CCNode:onExit()
end

function LongJingBuyView:setCloseCallback(func) --f(void)
    self.m_onClose = func
end

function LongJingBuyView:setYesCallback(func) --f(int)
    self.m_onYes = func
end

function LongJingBuyView:setLimitMsg(equipId) --void-int
    self.m_limitLabel:setString("")
    self.m_btnOk:setEnabled(true)
-- //    auto& info = EquipmentController:getInstance():EquipmentInfoMap[equipId]
    local ec = EquipmentController:call("getInstance")
    local info = ec:call("getEquipInfoById", equipId)  --EquipmentInfo
    if not info then
        return
    end

    local info_Prv_level = info:call("getPrv_level")
    -- loprint("info_Prv_level = ", info_Prv_level)
    if (info_Prv_level ~= 0) then
-- //        auto& needEquip = EquipmentController:getInstance():EquipmentInfoMap[info.prv_level]
        local needEquip = ec:call("getEquipInfoById", info_Prv_level)
        if (needEquip) then
            local colorName = CCCommonUtilsForLua:call("getColorName", needEquip:call("getColor"))
            local equipName = _lang(needEquip:call("getName"))
            self.m_limitLabel:setString(_lang_2("111688", colorName, equipName))
            -- loprint("limit label = ", equipName)
            if ( ec:call("IsHaveEquipById", info_Prv_level) ~= "" ) then
                self.m_limitLabel:setColor(cc.GREEN)
                self.m_btnOk:setEnabled(true)
            else 
                self.m_limitLabel:setColor(cc.RED)
                self.m_btnOk:setEnabled(false)
            end
        end
    end
    
    self.m_subNode:removeAllChildren()
    local strEquip = CC_ITOA(equipId)
    local show1 = CCCommonUtilsForLua:call("getPropById", strEquip, "show1")
    local num1 = CCCommonUtilsForLua:call("getPropById", strEquip, "num1")
    local para1 = CCCommonUtilsForLua:call("getPropById", strEquip, "para1")
    local dialog_initial = CCCommonUtilsForLua:call("getPropById", strEquip, "dialog_initial")
    local num_initial = CCCommonUtilsForLua:call("getPropById", strEquip, "num_initial")
    local ran_initial = CCCommonUtilsForLua:call("getPropById", strEquip, "ran_initial")

    self.m_noticeLabel:setString("")
    if strEquip=="1140601" or strEquip=="1140602" or strEquip=="1140603" or strEquip=="1140604" or strEquip=="1140605" then
        self.m_noticeLabel:setString(_lang("111648"))
    end
    
    loprint("LongJingBuyView | show1=", show1, ", num1=", num1, ", para1=", para1, ", dialog_initial=", dialog_initial, ", num_initial=", num_initial, ", ran_initial=", ran_initial)

    --vec<str>
    local sVec = string.split(show1, "|")
    local nVec = string.split(num1, "|")
    local pVec = string.split(para1, "|")
    --特殊处理，因为楼下这些空字符串，仍然会分割返回自身，导致判断出问题。
    dialog_initial = string.trim(dialog_initial)
    local extSVec = string.len(dialog_initial) > 0 and string.split(dialog_initial, "|") or {}
    num_initial = string.trim(num_initial)
    local extNVec = string.len(num_initial) > 0 and string.split(num_initial, "|") or {}
    ran_initial = string.trim(ran_initial)
    local extPVec = string.len(ran_initial) > 0 and string.split(ran_initial, "|") or {}

    -- for k,v in ipairs(extSVec) do
    --     loprint("vec: k=", k, ", v=", v)
    -- end
    -- loprint("#extSVec=", #extSVec, ", #extNVec=", #extNVec, ", #extPVec=", #extPVec)

    local isLongjing2023 = EquipmentController:call("getInstance"):call("isLongjing2023ById", equipId)
    if isLongjing2023 then
        self:setPropData2023(strEquip)
        self:updateparaNodes()
        return
    end
    
    local count = math.min(#sVec, #nVec, #pVec)
    local extCount = math.min(#extSVec, #extNVec, #extPVec)
    for i = 1, self.m_desCount do
        if count >= i then
            local format = "%"
            local pm = "+"

            local tmpVec = string.split(pVec[i], "@")
            if #tmpVec > 0 then
                format = CCCommonUtilsForLua:call("getEffFormat", tmpVec[1])
                pm = CCCommonUtilsForLua:call("getEffPM", tmpVec[1])
            end

            self.m_desPara[i]:setString(_lang(sVec[i]))
            self.m_desNum[i]:setString(pm .. nVec[i] .. format)

            self.m_desPara[i]:setColor(r1_color)
            self.m_desNum[i]:setColor(r2_color)

        elseif extCount + count >= i then
            local fEx = "%"
            local exPm = "+"
            local tpVec = string.split(extPVec[i - count], "@")
            if #tpVec > 0 then
                fEx = CCCommonUtilsForLua:call("getEffFormat", tpVec[1])
                exPm = CCCommonUtilsForLua:call("getEffPM", tpVec[1])
            end
            self.m_desPara[i]:setString(_lang(extSVec[i - count]))
            self.m_desNum[i]:setString(exPm .. extNVec[i - count] .. fEx)

            self.m_desPara[i]:setColor(r3_color)
            self.m_desNum[i]:setColor(r3_color)

        else
            self.m_desPara[i]:setString("")
            self.m_desNum[i]:setString("")

        end
    end

    self:updateparaNodes()
end

function LongJingBuyView:updateparaNodes()
    local tmpY = 0
    local paraH = 30
    for i = 1, self.m_desCount - 1 do
        local h = self.m_desPara[i]:getContentSize().height * self.m_desPara[i]:getScaleY()
        if h > paraH then
            tmpY = tmpY + h - paraH
        end
        self.m_paraNode[i + 1]:setPositionY(self.m_paraNode[i + 1]:getPositionY() - tmpY)
    end
end

function LongJingBuyView:removeWaitInter(obj)
    if (self.m_waitInterface) then
        self.m_waitInterface:call("remove")
        self.m_waitInterface = nil
    end
end

function LongJingBuyView:showDialog()
    local endPos = cc.p(self.m_nodeIcon:getPosition())
    local endScale = self.m_nodeIcon:getScale()
    local nodeSize = cc.size(150, 150)
    self.m_nodeIcon:setScale(0.8)
    if (CCCommonUtilsForLua:call("isIosAndroidPad")) then
        self.m_nodeIcon:setScale(0.8 * endScale)
    end

    self.m_startPos = self.m_nodeIcon:getParent():convertToNodeSpace(self.m_startPos)
    if (self.m_priceType ~= -1) then
        self.m_startPos.x = self.m_startPos.x + nodeSize.width * 0.4
        self.m_startPos.y = self.m_startPos.y + nodeSize.height * 0.4
    end
    self.m_nodeIcon:setPosition(self.m_startPos)

    self.m_nodeIcon:runAction( cc.Sequence:create( cc.EaseExponentialOut:create( cc.MoveTo:create(0.5, endPos) ), nil ) )
    self.m_nodeIcon:runAction( cc.Sequence:create( cc.ScaleTo:create(0.25, endScale), nil ) )
    self.m_nodeIcon:runAction( cc.Sequence:create( cc.DelayTime:create(0.15), cc.CallFunc:create(function() self:showBG() end), nil ) )
end

function LongJingBuyView:showBG()
    self.m_sprBG:setVisible(true)
    self.m_sprBG:runAction(cc.Sequence:create(cc.FadeIn:create(0.1), nil))
end

function LongJingBuyView:closeDialog()
    if self.m_sprBG then
        self.m_sprBG:stopAllActions()
        self.m_nodeIcon:stopAllActions()
        
        if (self.m_onClose) then
            self.m_onClose()
            self.m_onClose = nil
        end
        self:call("closeSelf")
    end
end

function LongJingBuyView:onTouchBegan(x, y)
    if (isTouchInside(self.m_touchNode, x, y)) then
        return false
    end
    self.m_sprBG:getParent():runAction( cc.Sequence:create(cc.ScaleTo:create(0.25, 0),cc.CallFunc:create(function() self:closeDialog() end), nil) )
-- //    self.m_nodeIcon:runAction(cc.Sequence:create(cc.ScaleTo:create(0.25, 0),NULL))
    return true
end

function LongJingBuyView:onTouchEnded(x, y)
    --
end

function LongJingBuyView:onOkBuyResource()
    if (self.m_priceType < WorldResourceType.WorldResource_Max and self.m_priceType >= 0) then
        if (self.m_priceType == WorldResourceType.Gold) then
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("GoldExchangeView_NEW"), "name")
            LuaController:call("openPopViewInLua", dict)
            -- PopupViewController:getInstance():addPopupInView(GoldExchangeView_NEW:create())
        else
            local view = require("game.CommonPopup.UseResToolView"):create(self.m_priceType)
            PopupViewController:addPopupInView(view)
        end
    end
end

function LongJingBuyView:keyPressedBtnOk(pSender, pCCControlEvent)
    -- loprint("---------keyPressedBtnOk--------------")
    if (self.m_waitInterface) then
        return
    end
    local price = self.m_price * self.m_numCurrent
    if (self.m_priceType == -1) then
        local gd = GlobalData:call("shared")
        if (gd:getProperty("playerInfo"):getProperty("allianceInfo"):getProperty("alliancepoint") < price) then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang("115827"))
            return
        end
    elseif (self.m_priceType < WorldResourceType.WorldResource_Max) then
        if not CCCommonUtilsForLua:call("isEnoughResourceByType", self.m_priceType, price) then
            if(self.m_priceType < WorldResourceType.WorldResource_Max and self.m_priceType >= 0)then
                if(self.m_priceType == WorldResourceType.Gold) then
                    YesNoDialog:call("gotoPayTips")
                    if (self.m_onClose) then
                        self.m_onClose()
                        self.m_onClose = nil
                    end
                    self:call("closeSelf")
                elseif (self.m_priceType == WorldResourceType.LongJing) then
                    --打开龙晶获取界面
                    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
                    PopupViewController:call("addPopupView", ItemGetMethodView:create("crystal"))
                    self:closeDialog()
                    -- local res =  CCCommonUtilsForLua:call("getResourceNameByType", self.m_priceType)
                    -- local showString = _lang_1("111656", res)
                    -- local dialog = YesNoDialog:call("showYesDialog",showString,false,nil,false) --YesNoDialog*
                    -- dialog:call("setYesButtonTitle", _lang("101274")) --//确定
                    -- self:closeDialog()
                else
                    local res =  CCCommonUtilsForLua:call("getResourceNameByType", self.m_priceType)
                    local showString = _lang_2("104943",res, res)
                    local dialog = YesNoDialog:call("showYesDialog", showString,false,cc.CallFunc:create(function() self:onOkBuyResource() end ), false)
                    dialog:call("setYesButtonTitle", _lang_1("104944",res))
                    -- self:closeDialog()
                end
            end
            return
        end
    else
        local tc = ToolController:call("getInstance")
        local tInfo = tc:call("getToolInfoByIdForLua", self.m_priceType)
        if (tInfo:call("getCNT") < price) then
            local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
            PopupViewController:call("addPopupView", ItemGetMethodView:create(tostring(self.m_priceType)))
            self:closeDialog()
            return
        end
    end
    
    if (self.m_numCurrent>1) then
        local des = self.m_lblTitle:getString() .. " x " .. CC_ITOA(self.m_numCurrent)
        local showString = _lang_1("104954", des)
        if (self.m_priceType == -1) then
            showString = _lang_1("115817", des)
        end
        YesNoDialog:call("showYesDialog", showString,false, cc.CallFunc:create(function() self:onOKBuy() end),false)
    else
        self:onOKBuy()
    end
end

function LongJingBuyView:onOKBuy()
    if (self.m_onYes) then
        local gc = GameController:call("getInstance")
        self.m_waitInterface = gc:call("showWaitInterface1", self)

        local t = self

        local playBuyEffect_Handler = function () self:playBuyEffect() end
        local handler = t:registerHandler(playBuyEffect_Handler)
        CCSafeNotificationCenter:registerScriptObserver(self, handler, MSG_BUY_CONFIRM_OK)

        local playBuyWithoutEffect_Handler = function () self:playBuyWithoutEffect() end
        local handler = t:registerHandler(playBuyWithoutEffect_Handler)
        CCSafeNotificationCenter:registerScriptObserver(self, handler, MSG_BUY_CONFIRM_OK_WITHOUT_TWEEN)

        -- self.m_onYes:setObject(CCInteger:create(self.m_numCurrent))
        self.m_onYes(self.m_numCurrent)
    end
end

function LongJingBuyView:playBuyWithoutEffect(ccObj)
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_BUY_CONFIRM_OK_WITHOUT_TWEEN)
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_BUY_CONFIRM_OK)

    if (self.m_waitInterface) then
        self.m_waitInterface:call("remove")
        self.m_waitInterface=nil
    end
    self:hideEffect()
end

function LongJingBuyView:playBuyEffect(ccObj)
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_BUY_CONFIRM_OK_WITHOUT_TWEEN)
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_BUY_CONFIRM_OK)
    if (self.m_waitInterface) then
        self.m_waitInterface:call("remove")
        self.m_waitInterface=nil
    end

    if not self.m_sprBG then
        self:hideEffect()
        return
    end

    self.m_sprBG:setVisible(false)
    local centrePos = cc.p(self.m_sprBG:getPosition())

    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        self.m_nodeIcon:runAction(cc.Sequence:create(cc.ScaleTo:create(1.4, 1 * 1.9), nil))
    else 
        self.m_nodeIcon:runAction(cc.Sequence:create(cc.ScaleTo:create(1.4, 1), nil))
    end

    self.m_nodeIcon:runAction(cc.Sequence:create(cc.EaseExponentialOut:create(cc.MoveTo:create(1, centrePos)),nil))
    self.m_nodeIcon:runAction(cc.Sequence:create(cc.DelayTime:create(0.8),cc.CallFunc:create(function() self:showEffect() end), nil))
    self.m_nodeIcon:runAction(cc.Sequence:create(cc.DelayTime:create(2.5),cc.CallFunc:create(function() self:flyIcon() end), nil))
end

function LongJingBuyView:showEffect()
    SoundController:call("sharedSound"):call("playEffects", Music_Sfx_UI_secret)
    local centrePos = cc.p(self.m_sprBG:getPosition())
    for i = 1, 7, 1 do
        local particle = ParticleController:call("createParticle", "MallBag_" .. i)
        particle:setPosition(centrePos)
        self.m_sprBG:getParent():addChild(particle, self.m_nodeIcon:getZOrder()-1)
    end
end

function LongJingBuyView:flyIcon()
    self.m_nodeIcon:runAction(cc.Sequence:create(cc.ScaleTo:create(0.3, 0),cc.CallFunc:create(function() self:hideEffect() end), nil))
end

function LongJingBuyView:hideEffect()
        self:closeDialog()
end

function LongJingBuyView:setCostString()
    local costVal = self.m_price * self.m_numCurrent
    -- loprint("LongJingBuyView:setCostString() | m_price=", self.m_price, ", m_numCurrent=", self.m_numCurrent)
    self.m_costNum:setString(CC_CMDITOA(costVal))
    if (self.m_priceType == -1)  then
        local gd = GlobalData:call("shared")
        if (gd:getProperty("playerInfo"):getProperty("allianceInfo"):getProperty("alliancepoint") < costVal) then
            self.m_costNum:setColor(cc.RED)
        else
            self.m_costNum:setColor(cc.c3b(255, 225, 0))
        end
    elseif (self.m_priceType < WorldResourceType.WorldResource_Max) then
        if not CCCommonUtilsForLua:call("isEnoughResourceByType", self.m_priceType, costVal) then
            self.m_costNum:setColor(cc.RED)
        else
            self.m_costNum:setColor(cc.WHITE)
        end
    else
        local tc = ToolController:call("getInstance")
        local info = tc:call("getToolInfoByIdForLua", self.m_priceType)
        if (info:call("getCNT") < costVal) then
            self.m_costNum:setColor(cc.RED)
        else
            self.m_costNum:setColor(cc.WHITE)
        end
    end
end

function LongJingBuyView:setPropData2023(strEquip)
    local level = 0
    -- 基本属性
    local levelCfg = LongJingCtl:getDgNewCfgByParams(strEquip, '0', level)
    local sVec = string.split(levelCfg.value_name , "|")
    local nVec = string.split(levelCfg.dg_value , "|")
    local pVec = string.split(levelCfg.effect_value_type, "|")
    local pmVec = string.split(levelCfg.dg_effect, "|")
    -- 高级属性
    local levelCfgAdvanced = LongJingCtl:getDgNewCfgByParams(strEquip, '1', level)
    local effect_advanced = levelCfgAdvanced.value_name 
    local value_advanced = levelCfgAdvanced.dg_value 
    local para_advanced = levelCfgAdvanced.effect_value_type 
    local effect_Pm = levelCfgAdvanced.dg_effect
    local extSVec = string.len(effect_advanced) > 0 and string.split(effect_advanced, "|") or {}
    local extNVec = string.len(value_advanced) > 0 and string.split(value_advanced, "|") or {}
    local extPVec = string.len(para_advanced) > 0 and string.split(para_advanced, "|") or {}
    local extPmVec = string.len(effect_Pm) > 0 and string.split(effect_Pm, "|") or {}

    local count = math.min(#sVec, #nVec, #pVec)
    local extCount = math.min(#extSVec, #extNVec, #extPVec)
    for i = 1, self.m_desCount do
        if count >= i then
            local format = pVec[i] == "1" and "" or "%"
            local pm = "+"
            if #pmVec > 0 then
                pm = CCCommonUtilsForLua:call("getEffPM", pmVec[i])
            end

            self.m_desPara[i]:setString(_lang(sVec[i]))
            self.m_desNum[i]:setString(pm .. nVec[i] .. format)

            self.m_desPara[i]:setColor(r1_color)
            self.m_desNum[i]:setColor(r2_color)
        elseif extCount + count >= i then
            local eIdx = i-count
            local fEx = extPVec[eIdx] == "1" and "" or "%"
            local exPm = "+"
            if #extPmVec > 0 then
                exPm = CCCommonUtilsForLua:call("getEffPM", extPmVec[eIdx])
            end
            self.m_desPara[i]:setString(_lang(extSVec[eIdx]))
            self.m_desNum[i]:setString(exPm .. extNVec[eIdx] .. fEx)

            self.m_desPara[i]:setColor(r4_color)
            self.m_desNum[i]:setColor(r4_color)
        else
            self.m_desPara[i]:setString("")
            self.m_desNum[i]:setString("")
        end
    end
end

return LongJingBuyView
