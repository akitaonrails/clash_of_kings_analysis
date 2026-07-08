local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
-- 由于金条支付问题，原UI服用性太高，因此单独做一个来适应新的需求
-- 目前仅支持金条支付，其他支付方式请使用LibaoTabGroupView

local superClass = Drequire("game.LiBao.LibaoTabGroupView")
local LibaoTabGroupView_New = class("LibaoTabGroupView_New",superClass)
LibaoTabGroupView_New.__index = LibaoTabGroupView_New


BULLION_PAYMENT_TYPE = 39

function LibaoTabGroupView_New:create( firstPageId )  
    local view = LibaoTabGroupView_New.new()
    if view:initView(firstPageId) == false then
        return nil
    end
    return view
end

function LibaoTabGroupView_New:onCleanup( )
    LiBaoController.getInstance():destoryFactory()
    GlobalDataCtr.setViewCokPayment(false)
    UiCompoentControoller.layer:setJump(true)
end 
function LibaoTabGroupView_New:initView( firstPageId )
    if self:init(true, 1) == false then
        dump("LibaoTabGroupView_New init error")
        return false
    end

    UiCompoentControoller.layer:setJump(false)
    GlobalDataCtr.setGoldButtonByBullionPaymement(false)
    ModifyLibaoMgrInst:resetPriceGroupIdx()
    self.m_saveCurCellIndex = nil
    self:setHDPanelFlag(true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 502, true)
    CCLoadSprite:call("loadDynamicResourceByName", "equipment")
    CCLoadSprite:call("loadDynamicResourceByName", "ServerShop_face")
    self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    local realSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(getWinSize())

    local  proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/Lua_LibaoTabGroupView1.ccbi"

    local CustomUtility = Drequire("Editor.CustomUtility")
    local ccbNode = CustomUtility:LoadUi(ccbiURL, self, self, true)
    if ccbNode == nil then
        dump("LibaoCommonPopupView loadccb error")
        return false
    end
    self:addChild(ccbNode)
  --  ccbNode:setPositionY(-100)
    self.m_ccbNode = ccbNode
    
    
     local offsetY = GlobalDataCtr.setViewCokPayment(true,{
        offestY = 66,
        rootNode = self.m_infoList,
        offestNode = self.m_ccbNode
    })

    
    self:initaGoShop()
   
    -- self:setTitleName(getLang("101221"))
    self.m_titleTxt:setString(getLang("9480000"))

    local viewSize =  self.viewSize or self.m_infoList:getContentSize() 
     self.m_infoList:setPositionY(viewSize.height + offsetY)
   --  self.m_infoList:setPositionY(viewSize.height )
    local minHeight = 960
    if viewSize.height < minHeight then
        local scale = viewSize.height / minHeight
        self.m_infoList:setScale(scale)
        self.viewSize = cc.size(640, viewSize.height / scale)
        self.m_infoList:setContentSize(self.viewSize)
    else
        self.viewSize = viewSize
    end

    -- 左右滑动按钮
    local turnNode = cc.Node:create()
    self.m_infoList:addChild(turnNode, 1)
    local libaoPngHeight = 500
    turnNode:setPosition(cc.p(0, self.viewSize.height - libaoPngHeight * 0.5))
    self.m_turnNode = turnNode

    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)
    self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "lua/"
    loadLuaResource(self.rootPath .. "/resources/LiBaoCommonView.plist")
    -- local frameStr = "Common666_ICON_jiantou01.png"
    -- local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(frameStr)
    -- if not frame then
    --     frameStr = "c513_change_btn.png"
    -- end

    local function addTurnBtn(side)
        local turnBtn = cc.ControlButton:create()
        turnBtn:setPreferredSize(cc.size(62, 62))
        turnBtn:setEnabled(true)
        local tmpNode = cc.Node:create()
        turnNode:addChild(tmpNode)
        tmpNode:addChild(turnBtn)
        local touchSacleNode = Drequire("utils.CommonTouchScaleSprite"):create("Common666_ICON_jiantou01.png", "c513_change_btn.png")
        tmpNode:addChild(touchSacleNode)
        if side == 0 then
            -- 左边箭头
            tmpNode:setPosition(cc.p(50, 0))
        else
            -- 右边箭头
            tmpNode:setPosition(cc.p(self.viewSize.width - 50, 0))
            tmpNode:setScaleX(-1)
        end
        -- CCCommonUtilsForLua:call("setButtonSprite", turnBtn, 'a_null.png')
        turnBtn:addHandleOfControlEvent(function(eventName,sender)
            self:touchMoveCell(side)
        end, CCControlEventTouchUpInside)
    end
    addTurnBtn(0)
    addTurnBtn(1)

    local pageNode = cc.Node:create()
    turnNode:addChild(pageNode)
    pageNode:setPosition(cc.p(self.viewSize.width*0.5, 35 - libaoPngHeight*0.5))
    self.m_pageNode = pageNode

    -- 首冲提示按钮
    self.m_beFirst = LiBaoController.getInstance().firstPaySign
    if self.m_beFirst and CCCommonUtilsForLua:isFunOpenByKey("daily_pay_first") then
        local view = Drequire("game.LiBao.Lua_GoldAdCommonFirstView").new()
        self.m_infoList:addChild(view, 2)
        view:setPosition(cc.p(50, self.viewSize.height - 100))
        self.m_FirstSign = view
    else
        self.m_beFirst = false
    end

    -- 各按钮页签
    self.m_btnLbl1:setString(getLang("9480001"))
    self.m_btnLbl2:setString(getLang("9480002"))
    self.m_btnLbl1:setColor(self:getTabTxtColor(1))
    self.m_btnLbl2:setColor(self:getTabTxtColor(2))

    self:registerTouchFuncs()

    self:initExchangeInfo()
    registerNodeCcbEventHandler(self, ccbNode)

    self.btnShow = {}
    self.btnShow[2] = true
    local width = self.viewSize.width
    if self.tabItemList[1] then
        self.btnShow[1] = true
    else
        self.m_btnTab_1:setVisible(false)
    end
    if #self.groupList > 0 then
        self.btnShow[3] = true
        self.m_btnLbl3:setColor(self:getTabTxtColor(3))
    else
        self.m_tab4Spr:setVisible(false)
        self.m_btnTab_4:setVisible(false)
        self.m_btnTab_3:setVisible(false)
    end

    -- 蛋疼的没想一套写法的逻辑，直接把全部情况都展示来计算
    -- 第二项必然存在
    if self.btnShow[1] and not self.btnShow[3] then
        -- 第一项有，第三项咩有
        local btnW = width / 2
        for i = 1, 2 do
            local btn = self["m_btnTab_"..i]
            local baseNode = self["m_tabNode" .. i]
            btn:setPreferredSize(cc.size(btnW, 56))
            baseNode:setPositionX(btnW * ( i - 0.5))
        end
    elseif not self.btnShow[1] and self.btnShow[3] then
        -- 第一项咩有，第三项有
        local btn4_Offset = 80
        local btnW = (width - btn4_Offset) / 2
        for i = 2, 3 do
            local btn = self["m_btnTab_"..i]
            local baseNode = self["m_tabNode" .. i]
            btn:setPreferredSize(cc.size(btnW, 56))
            baseNode:setPositionX(btnW * ( i - 1 - 0.5))
        end
    elseif not self.btnShow[1] and not self.btnShow[3] then
        -- 第一项咩有，第三项咩有
        self.m_tabNode2:setPositionX(width*0.5)
        self.m_btnTab_2:setPreferredSize(cc.size(width, 56))
    end

    self.firstPageId = firstPageId

    if   GlobalDataCtr.isOpenCokPayment() and self.firstPageId == BULLION_PAYMENT_TYPE 
    and self.tabItemList[BULLION_PAYMENT_TYPE]  then
        
        self:onClickBtn(3,BULLION_PAYMENT_TYPE) 
    else 
        local isFind = false
        if self.firstPageId and self.groupList then
            if self.btnShow[1] then
                isFind = table.find( self.tabItemList[1], function ( cur )
                    return self.firstPageId == cur.id
                end)
                if isFind then self:onClickBtn(1) end
            end
            if not isFind and self.btnShow[3] then
                for _,value in pairs(self.groupList) do
                  --  if self.tabItemList[value] then
                        isFind = table.find( self.tabItemList[value] , function ( cur )
                            return self.firstPageId == cur.id
                        end)
                    --end 
                    if isFind then 
                        self:onClickBtn(3, value)
                        break 
                    end
                end
            end
        end
    
        if not isFind then
            for i = 1, 3 do
                if self.btnShow[i] then
                    self:onClickBtn(i)
                    break
                end
            end
        end
    end 
   

    ModifyLibaoMgrInst:tryListenPayBack()
    return true
end

function LibaoTabGroupView_New:onEnter()
    superClass.onEnter(self)
   -- GlobalDataCtr.setGoldButtonByBullionPaymement(true)
 end

function LibaoTabGroupView_New:onExit()
   superClass.onExit(self)
 --  GlobalDataCtr.setGoldButtonByBullionPaymement(false)
end
return LibaoTabGroupView_New

