--@author: mm
--@date: 2016-11-24

local CC_SECTOA = format_time
local CC_ITOA = tostring
local isTouchInside = touchInside

require("game.longjing.EquipLongjingVars") --EquipLongjingVars


--touch优先级
local TouchPriority =
{
    Touch_Default = 1, --//默认touch优先级
    Touch_Popup_Item = 2, --//嵌入面板内元素touch优先级
    Touch_Popup = 3, --//嵌入面板touch优先级
    Touch_Imperial_City = 4, --//主城建筑touch优先级
}

--c const
local EQUIP_BAG_SHOW_DES = "equip.bag.show.des"
local MSG_BUY_CONFIRM_OK = "buy.confirm.ok"
local bgColorH = {108, 190, 285, 24, 52}
local bgColorS = {0.7, 0.7, 1.0, 1.0, 1.0}
local bgColorB = {1.0, 1.0, 1.0, 1.0, 1.0}

--class
local EquipLongjingView = class("EquipLongjingView",
    function()
        return PopupBaseView:create()
    end
)
local EquipLongjingTitle2023Cell = class(" EquipLongjingTitle2023Cell", cc.Layer)
local LongJingCtl = require('game.longjing.LongJingCtl')

--fields
EquipLongjingView.m_enterPage = -1 --0
EquipLongjingView.ccbNode = nil

EquipLongjingView.m_bgNode = nil --CCNode
EquipLongjingView.m_infoNode = nil --CCNode
EquipLongjingView.m_nameLabel = nil --CCLabelIF
EquipLongjingView.m_btn = nil --CCControlButton
EquipLongjingView.m_bottomNode = nil --CCNode
EquipLongjingView.m_buildBG = nil --CCScale9Sprite

EquipLongjingView.m_color1Btn = nil --CCControlButton
EquipLongjingView.m_color2Btn = nil --CCControlButton
EquipLongjingView.m_color3Btn = nil --CCControlButton
EquipLongjingView.m_color4Btn = nil --CCControlButton
EquipLongjingView.m_color5Btn = nil --CCControlButton
EquipLongjingView.m_helpBtn = nil --CCControlButton
EquipLongjingView.m_parNode = nil --CCNode
EquipLongjingView.m_scrollView = nil --CCScrollView

EquipLongjingView.m_itemId = 0 --int
EquipLongjingView.m_curIdx = 0 --int
EquipLongjingView.m_page = 0 --int
EquipLongjingView.m_extH = 0 --int
EquipLongjingView.m_isInitEnd = false --bool
EquipLongjingView.m_enterPage = 0 --int

EquipLongjingView.m_curList = nil --vector<int>
EquipLongjingView.m_sumLongPrice = 0 --int
EquipLongjingView.m_waitInterface = nil --WaitInterface*

EquipLongjingView.longjing2023List = nil --vector<int>

--解析新的龙晶前置表
local XML_DATA = {}
local function initXMLData()
    XML_DATA = {}
    local tempData = CCCommonUtilsForLua:getGroupByKey("dragon_crystal_condition")
    for _,info in pairs(tempData or {}) do
        local id = info.crystalid
        local position = string.split(info.position,";")
        local relation = {}
        if info.relation then
            local limitLines = string.split(info.relation,"|") or {}
            for k,v in pairs(limitLines) do
                relation[#relation+1] = string.split(v,";")
            end
        end
        local condition = {}
        if info.condition then
            condition = string.split(info.condition,"|")
        end
        XML_DATA[id] = {color = info.color, position = position,relation = relation, condition = condition}
    end
end

--functions
function EquipLongjingView:create(param)
    local view = EquipLongjingView.new()
    param = param or 1 --默认开启第一页
    if view:initView(param) == false then
        return nil
    end
    return view
end

function EquipLongjingView:initView(param) --int
	if FunOpenController:isUnlock("fun_dragonGlass", true) == false then
		return false
	end
    if self:init(true, 0) == false then
        MyPrint("EquipLongjingView init error")
        return false
    end

    self.m_enterPage = param
    CCLoadSprite:call("doResourceByCommonIndex", 11, true)
    self:setHDPanelFlag(true)

    --读取ccbi
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "EquipLongjingView_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        return false
    end
    self.ccbNode = nodeccb
    self:addChild(nodeccb)        
    self:setContentSize(nodeccb:getContentSize())
    self:changeBGHeight(self.m_buildBG)

    local extH = self:call("getExtendHeight")
    self.m_extH = extH   
    self.m_infoNode:setContentSize(cc.size(self.m_infoNode:getContentSize().width, self.m_infoNode:getContentSize().height+extH))
    self.m_infoNode:setPositionY(self.m_infoNode:getPositionY()-extH)
    self.m_parNode:setPositionY(self.m_parNode:getPositionY()+extH/2)
	CCCommonUtilsForLua:call("adaptIphoneX", self.m_parNode, NODEPOS_X.BOTTOM)
    CCCommonUtilsForLua:call("adaptIphoneX", self.m_infoNode, NODEPOS_X.CENTER)
    
    self.m_scrollView = cc.ScrollView:create(self.m_infoNode:getContentSize())
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL) --kCCScrollViewDirectionVertical
    self.m_infoNode:addChild(self.m_scrollView)
    local function scrollViewDidScroll( view )
        return self:scrollViewDidScroll(view)
    end
    self.m_scrollView:setDelegate()
    self.m_scrollView:registerScriptHandler(scrollViewDidScroll, cc.SCROLLVIEW_SCRIPT_SCROLL)
 
    self.m_bottomNode:setPositionY(self.m_bottomNode:getPositionY()-extH)
	CCCommonUtilsForLua:call("adaptIphoneX", self.m_bottomNode, NODEPOS_X.BOTTOM)
    -- self.m_btn:setSwallowsTouches(false)    
    
    CCCommonUtilsForLua:call("setButtonTitle", self.m_color1Btn, getLang("111734"))
    CCCommonUtilsForLua:call("setButtonTitle", self.m_color2Btn, getLang("111735"))
    CCCommonUtilsForLua:call("setButtonTitle", self.m_color3Btn, getLang("111736"))
    CCCommonUtilsForLua:call("setButtonTitle", self.m_color4Btn, getLang("111737"))
    CCCommonUtilsForLua:call("setButtonTitle", self.m_color5Btn, getLang("111738"))
    
    if (CCCommonUtilsForLua:call("isFlip")) then
        local pos1 = cc.p(self.m_color1Btn:getParent():getPosition()) --table
        self.m_color1Btn:getParent():setPosition(self.m_color5Btn:getParent():getPosition())
        self.m_color5Btn:getParent():setPosition(pos1)
        
        local pos2 = cc.p(self.m_color2Btn:getParent():getPosition())
        self.m_color2Btn:getParent():setPosition(self.m_color4Btn:getParent():getPosition())
        self.m_color4Btn:getParent():setPosition(pos2)
    end
     
    CCCommonUtilsForLua:call("setButtonTitle", self.m_btn, getLang("111732"))
   
    self.m_curIdx = 4
    self.m_isInitEnd = false
    self.m_waitInterface = nil

    --时机系列
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    --触控系列
    local function onTouch(eventType, x, y)  
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            -- return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end

    if CCCommonUtilsForLua:call("isFunOpenByKey", "dragon_crystal_617") then
        initXMLData()
    end

    self:registerScriptTouchHandler(onTouch)
    self:onRefreshData(self.m_enterPage)
    return true
end

function EquipLongjingView:onEnter()
    UIComponent:call("showPopupView", 0)
    self:setTitleName(getLang("111652"))

    local t = self
    local onRetSellEquipHandler = function () self:onRetSellEquip() end
    local handler = t:registerHandler(onRetSellEquipHandler)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, EQUIP_BAG_SHOW_DES)

    local onRetBuyEquipHandler = function () self:onRetBuyEquip() end
    local handler = t:registerHandler(onRetBuyEquipHandler)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, MSG_BUY_CONFIRM_OK)
    
    self.m_isInitEnd = false
    registerScriptObserver(self, self.onRefreshCrystalData, "LONGJING_CHARGE_FINISH")
    registerScriptObserver(self, self.onRefreshCrystalData, "RefreshCrystal")
    
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)
    self:onRefreshCrystalData()
end

function EquipLongjingView:onExit()
    UIComponent:call("showEquipOrBagBtn", 0)   
    CCSafeNotificationCenter:unregisterScriptObserver(self, EQUIP_BAG_SHOW_DES)
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_BUY_CONFIRM_OK)
    unregisterScriptObserver(self, "LONGJING_CHARGE_FINISH")
    unregisterScriptObserver(self, "RefreshCrystal")
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", false)
end

function EquipLongjingView:onTouchBegan(x, y)
    self.touchX = x
    self.touchY = y
    return true
end

function EquipLongjingView:onTouchEnded(x, y)
    if ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 20 then
        return
    end
    local arr = self.m_scrollView:getContainer():getChildren()
    --如果获得的arr的元素格式并不对，再单独存储。
    for k, v in ipairs(arr) do
        local cell = v
        if cell and cell.cellTouchEnded then
            local st = cell:cellTouchEnded(x, y)
            if (st) then
                break
            end
        end
    end
end

function EquipLongjingView:getGuideNode(_key) -- ccnode* - string
    if (_key == "Longjing_Reset") then
        EquipLongjingVars.m_guideKey = _key
        return self.m_btn
    end
    return nil
end

function EquipLongjingView:onRefreshData(pageType) -- void-int
    self.m_page = pageType
    local toolCtl = ToolController:call("getInstance")
    local equipCtl = EquipmentController:call("getInstance")
    local m_dataList = toolCtl:getProperty("m_typeTools")[9] -- property = map<int, vec<int> > , data = vec<int>
    -- vector<int> m_dataList = ToolController::getInstance()->m_typeTools[9];
    
    self.m_curList = {}
    EquipLongjingVars.CurEquipUUid = ""
    self.m_sumLongPrice = 0
    self.curEquipIdList = {} --保存当前equipId，少一次遍历
    self.longjing2023List = {}
    self.longjing2023EquipIdList = {}
     -- 筛选以获得合适的second，在外部声明，否则里面会添加太多handler。
    local tp = {}
    tp.first = 0 --equipId
    tp.second = 0 --number
    local function lambdaFunction(mei) --MyEquipmentInfo
        if (mei:call("getEquipId") == tp.first) then
            tp.second = tp.second + 1
        end
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(lambdaFunction) --注册handler
    for k, v in ipairs(m_dataList) do
        local tmpToolId = v --int
        local info = toolCtl:call("getToolInfoByIdForLua", tmpToolId) --ToolInfo&
        local info_LongJing_price = tonumber(CCCommonUtilsForLua:call("getPropById", tostring(tmpToolId), "price_crystal")) --info:getProperty("LongJing_price") --float/double problem
        local info_color = info:getProperty("color") --int
        local info_equipId = info:getProperty("equipId") --string
        -- local positon = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_crystal_condition", info_equipId, "task_dialog")
        if (info_LongJing_price and info_LongJing_price > 0 and info_color == pageType) then
            local equipId = tonumber(info_equipId)              
            local eInfo = equipCtl:call("getEquipInfoById", equipId) --EquipmentInfo*
            if not eInfo then
                break
            end

            local longjing2023 = isFunOpenByKey("dragonglass_new_2023") and equipCtl:call("checkIsLongjing2023", equipId)
            if longjing2023 then
                local activateItemId = CCCommonUtilsForLua:call("getPropById", tostring(tmpToolId), "activate_item")
                local advancedItem = LongJingCtl:getDgNewCostItem(equipId, '0', 1)
                table.insert(self.longjing2023List, tmpToolId)
                -- costItem 1激活/充能基本,2充能高级
                table.insert(self.longjing2023EquipIdList,{itemId = tmpToolId,equipId = equipId, costItem1 = activateItemId,  costItem2 = advancedItem})
            else
                if ( eInfo:call("getLevel") == 30 ) then
                    if (CCCommonUtilsForLua:call("isFunOpenByKey", "30dragon_glass")) then
                        table.insert(self.m_curList, tmpToolId)
                        table.insert( self.curEquipIdList,{itemId = tmpToolId,equipId = equipId})
                    else 
                        break
                    end
                else 
                    table.insert(self.m_curList, tmpToolId)
                    table.insert( self.curEquipIdList,{itemId = tmpToolId,equipId = equipId})
                end
            end 
            
            if (EquipLongjingVars.CurEquipUUid == "") then
                EquipLongjingVars.CurEquipUUid = equipCtl:call("IsHaveEquipById", equipId)    
                --先重置
                tp.first = equipId
                tp.second = 0
                equipCtl:call("dumpMyEquipsForLua", handler) 
                if not longjing2023 then        
                    self.m_sumLongPrice = self.m_sumLongPrice + (tp.second * info_LongJing_price)
                end
            end
        end
    end
    --比较限制等级
    local function sortLongjing(itemId1, itemId2) -- bool - int/int
        local toolCtl = ToolController:call("getInstance")
        local info1 = toolCtl:call("getToolInfoByIdForLua", itemId1)
        local info2 = toolCtl:call("getToolInfoByIdForLua",itemId2)
        local info1_limitLv = info1:getProperty("limitLv")
        local info2_limitLv = info2:getProperty("limitLv")
        local ret = false
        if (info1_limitLv<info2_limitLv) then
            ret = true
        end
        return ret
    end

    if (self.m_sumLongPrice > 0) then
        self.m_btn:setEnabled(true)
    else
        self.m_btn:setEnabled(false)
    end

    if CCCommonUtilsForLua:call("isFunOpenByKey", "dragon_crystal_617") then
        self:onShowCell()--开关打开,新的龙晶前置解锁条件
    else
        table.sort(self.m_curList, sortLongjing)
        self:onShowData() --开关关闭走旧版龙晶配置
    end

    self.isHaveLongjing2023 = CCCommonUtilsForLua:call("isFunOpenByKey", "dragonglass_new_2023")  and #self.longjing2023List > 0
    if self.isHaveLongjing2023 then
        if not self.resLabelList then
            self.resLabelList = {self.m_ResLabel1, self.m_ResLabel2, self.m_ResLabel3}
        end
        if not self.m_PlusNodeList then
            self.m_PlusNodeList = {self.m_PlusNode1, self.m_PlusNode2, self.m_PlusNode3}
        end
        if not self.m_ResNodeList then
            self.m_ResNodeList = {self.m_ResNode1, self.m_ResNode2, self.m_ResNode3}
        end
        self:onShowCell2023()
    end
    
    self:onRefreshCrystalData()
end

function EquipLongjingView:onShowData()
    self.m_bgNode:removeAllChildren()
    
    local tbg = CCLoadSprite:call("loadResource","UI_UseSkill_picture_blackwhite.png") --Sprite
    local tBatchNode = cc.SpriteBatchNode:createWithTexture(tbg:getTexture()) --SpriteBatchNode
    local maxHight = getWinSize().height; --int
    local curHight = -500; --int
    local rgbColor = CCCommonUtilsForLua:call("covertHSBToRGB", bgColorH[self.m_page], bgColorS[self.m_page], bgColorB[self.m_page])
    while (curHight < maxHight) do
        local bg = CCCommonUtilsForLua:call("addFilterSprite","UI_UseSkill_picture_blackwhite.png", rgbColor, 0, 1.04, 4.4); --Sprite
        bg:setAnchorPoint(cc.p(0, 1))
        bg:setPosition(cc.p(0, curHight))
        curHight = curHight + bg:getContentSize().height
        tBatchNode:addChild(bg)
    end

    self.m_bgNode:addChild(tBatchNode)
    
    self.m_parNode:removeAllChildren()
    for i = 1, 2, 1 do
        local particle = ParticleController:call("createParticle", "SkillBG_G_" .. i )

        if (self.m_page == 1) then
            particle:setStartColor(cc.c4f(0, 1, 0, 1))
        elseif (self.m_page == 2) then
            particle:setStartColor(cc.c4f(0, 0.5, 1, 1))
        elseif (self.m_page == 3) then
            particle:setStartColor(cc.c4f(1, 0, 1, 1))
        elseif (self.m_page == 4) then
            particle:setStartColor(cc.c4f(1, 0.4, 0, 1))
        elseif (self.m_page == 5) then
            particle:setStartColor(cc.c4f(1, 1, 0, 1))
        end

        particle:setPositionY(i==1 and -self.m_extH/2 or self.m_extH/2)
        self.m_parNode:addChild(particle)
    end
    
    local cellW = 204
    local offX = 116
    local offY = 120
    EquipLongjingVars.dataSize = #self.m_curList
    
    local sumH = cellW * (2 + (EquipLongjingVars.dataSize-2)/2 )
    if (EquipLongjingVars.dataSize%2==0) then
        sumH = sumH - cellW
    end
    sumH = offY + sumH + offY
    
    local curY = sumH - offY
    self.m_scrollView:getContainer():removeAllChildren()

    --预知class，
    local EquipLongjingCell = Drequire("game.longjing.EquipLongjingCell")
    
    --注意LUA I从1开始的
    local length = #self.m_curList
    for i = 0, length - 1, 1 do
        local cell = EquipLongjingCell:create(self.m_curList[i + 1], i) --这里data是正确的，但是i是小1的index。
        if (i==0) then
            cell:setPosition(cc.p(offX+cellW, curY))
            curY = curY - cellW
        else
            local curX = offX
            if (i%4==0 or i%4==3) then
                curX = curX + cellW * 2
            end

            if (i%2==0) then
                curY = curY - cellW
            end

            cell:setPosition(cc.p(curX, curY))
        end
        self.m_scrollView:addChild(cell)
    end
    
    self.m_scrollView:setContentSize(cc.size(self.m_infoNode:getContentSize().width, sumH))
    self.m_scrollView:setContentOffset(cc.p(0, self.m_infoNode:getContentSize().height - sumH))
    
    self:updateColorBtns()
end

--新龙晶前置解锁
function EquipLongjingView:onShowCell()
    self.m_bgNode:removeAllChildren()
    local tbg = CCLoadSprite:call("loadResource","UI_UseSkill_picture_blackwhite.png") 
    local tBatchNode = cc.SpriteBatchNode:createWithTexture(tbg:getTexture())
    local maxHight = getWinSize().height
    local curHight = -500
    local rgbColor = CCCommonUtilsForLua:call("covertHSBToRGB", bgColorH[self.m_page], bgColorS[self.m_page], bgColorB[self.m_page])
    while (curHight < maxHight) do
        local bg = CCCommonUtilsForLua:call("addFilterSprite","UI_UseSkill_picture_blackwhite.png", rgbColor, 0, 1.04, 4.4); --Sprite
        bg:setAnchorPoint(cc.p(0, 1))
        bg:setPosition(cc.p(0, curHight))
        curHight = curHight + bg:getContentSize().height
        tBatchNode:addChild(bg)
    end

    self.m_bgNode:addChild(tBatchNode)
    
    self.m_parNode:removeAllChildren()
    for i = 1, 2, 1 do
        local particle = ParticleController:call("createParticle", "SkillBG_G_" .. i )

        if (self.m_page == 1) then
            particle:setStartColor(cc.c4f(0, 1, 0, 1))
        elseif (self.m_page == 2) then
            particle:setStartColor(cc.c4f(0, 0.5, 1, 1))
        elseif (self.m_page == 3) then
            particle:setStartColor(cc.c4f(1, 0, 1, 1))
        elseif (self.m_page == 4) then
            particle:setStartColor(cc.c4f(1, 0.4, 0, 1))
        elseif (self.m_page == 5) then
            particle:setStartColor(cc.c4f(1, 1, 0, 1))
        end

        particle:setPositionY(i==1 and -self.m_extH/2 or self.m_extH/2)
        self.m_parNode:addChild(particle)
    end
    
    self.m_scrollView:getContainer():removeAllChildren()

    local spr = CCLoadSprite:call("createSprite", "kji_line.png")
    self._spriteBatch = cc.SpriteBatchNode:createWithTexture(spr:getTexture())
    self.m_scrollView:addChild(self._spriteBatch)

    --预知class，
    local NewEquipLongjingCell = Drequire("game.longjing.NewEquipLongjingCell")

    local offX = 230
    local offY = 244
    local sumH = 0
    local maxRow = 1 --最大行数
    local function findMaxRow()
        for k,v in pairs(self.curEquipIdList) do
            if XML_DATA[tostring(v.equipId)] then
                local pos = XML_DATA[tostring(v.equipId)].position
                local row = tonumber(pos[2])
                if maxRow < row then
                    maxRow = row
                end
            end
        end
    end
    --绘制连线
    local function drawLine(startPosition,relations)       
        local function getAngleByPos(p1, p2)
            local p = {}
            p.x = p2.x - p1.x
            p.y = p2.y - p1.y   
            local r = math.atan2(p.y, p.x) * 180/ math.pi
            return r
        end       
        for k,v in pairs(relations) do        
            local spr = CCLoadSprite:call("createSprite", "kji_line.png")
            self._spriteBatch:addChild(spr)
            spr:setAnchorPoint(cc.p(0.5, 0.0))
            spr:setPosition(startPosition)     
            local angle = -getAngleByPos(startPosition,v) + 90
            local len = cc.pGetDistance(startPosition,v)
            local scale = len / spr:getContentSize().height
            spr:setRotation(angle)
            spr:setScaleY(scale)
        end
    end

    findMaxRow()
    sumH = maxRow * offY
    local length = #self.curEquipIdList
    for i=1, length do
        local equipId = tostring(self.curEquipIdList[i].equipId)
        local itemId = self.curEquipIdList[i].itemId
        if XML_DATA[equipId] then
            local pos = XML_DATA[equipId].position
            local pos_x = (tonumber(pos[1])-1) * offX + 90
            local pos_y = (maxRow - tonumber(pos[2])) * offY + offY/2
            local relations = XML_DATA[equipId].relation or {}
            local condition = XML_DATA[equipId].condition
            local relation = {}
            --连线
            for k,v in pairs(relations) do
                relation[#relation+1] = ccp(tonumber(v[1]-1) * offX + 90, (maxRow - tonumber(v[2])) * offY + offY/2)
            end
            drawLine(ccp(pos_x,pos_y),relation)
            local params = {itemId = itemId, equipId = tonumber(equipId),position = ccp(pos_x,pos_y),condition = condition}
            local cell = NewEquipLongjingCell:create(params) 
            cell:setPosition(ccp(pos_x, pos_y))
            self.m_scrollView:addChild(cell)
        end
    end

    self.m_scrollView:setContentSize(cc.size(self.m_infoNode:getContentSize().width, sumH))
    self.m_scrollView:setContentOffset(cc.p(0, self.m_infoNode:getContentSize().height - sumH))
    self:updateColorBtns()
end

--2023新龙晶cells
function EquipLongjingView:onShowCell2023()
    local csize = self.m_scrollView:getContentSize()
    local cOffset= self.m_scrollView:getContentOffset()
    -- 上标题新龙晶
    local cell1 = EquipLongjingTitle2023Cell:create({msg=getLang('52620210')}) 
    cell1:setPosition(cc.p(0, csize.height))
    self.m_scrollView:addChild(cell1)
    local NewEquipLongjingCell = Drequire("game.longjing.NewEquipLongjingCell")

    local offX = 230
    local offY = 260--244
    local sumH = 0
    local maxRow = 1 --最大行数
    --绘制连线
    local spr = CCLoadSprite:call("createSprite", "kji_line.png")
    local function drawLine(startPosition,relations, spriteBatchNode)       
        local function getAngleByPos(p1, p2)
            local p = {}
            p.x = p2.x - p1.x
            p.y = p2.y - p1.y   
            local r = math.atan2(p.y, p.x) * 180/ math.pi
            return r
        end       
        for k,v in pairs(relations) do        
            local spr = CCLoadSprite:call("createSprite", "kji_line.png")
            spriteBatchNode:addChild(spr)
            spr:setAnchorPoint(cc.p(0.5, 0.0))
            spr:setPosition(startPosition)     
            local angle = -getAngleByPos(startPosition,v) + 90
            local len = cc.pGetDistance(startPosition,v)
            local scale = len / spr:getContentSize().height
            spr:setRotation(angle)
            spr:setScaleY(scale)
        end
    end
    sumH =  maxRow * offY
    local length = #self.longjing2023EquipIdList
    for i=1, length do
        local equipData = self.longjing2023EquipIdList[i]
        local equipId = tostring(equipData.equipId)
        local itemId = equipData.itemId
        local pos = {2,1}--就一个直接固定position="2;1"
        local pos_x = (tonumber(pos[1])-1) * offX + 90
        local pos_y = (maxRow - tonumber(pos[2])) * offY + offY/2 + csize.height + 20
        local relations = equipData.relation or {}
        local condition = equipData.condition or {}
        local relation = {}
        --连线
        for k,v in pairs(relations) do
            relation[#relation+1] = ccp(tonumber(v[1]-1) * offX + 90, (maxRow - tonumber(v[2])) * offY + offY/2)
        end
        drawLine(ccp(pos_x,pos_y),relation, self._spriteBatch)
        local params = {itemId = itemId, equipId = tonumber(equipId),position = ccp(pos_x,pos_y),condition = condition}
        local cell = NewEquipLongjingCell:create(params) 
        cell:setPosition(ccp(pos_x, pos_y))
        self.m_scrollView:addChild(cell)
    end

    -- 下标题老龙晶
    local cell2 = EquipLongjingTitle2023Cell:create({msg=getLang('52620211')}) 
    cell2:setPosition(cc.p(0, csize.height+260))
    self.m_scrollView:addChild(cell2)

    local lj2023H = sumH + 80
    local newSumH = csize.height + lj2023H 
    self.m_scrollView:setContentSize(cc.size(self.m_infoNode:getContentSize().width, newSumH))
    self.m_scrollView:setContentOffset(cc.p(0, cOffset.y -lj2023H ))
end

function EquipLongjingView:updateColorBtns()
    self.m_color1Btn:setEnabled(true)
    self.m_color2Btn:setEnabled(true)
    self.m_color3Btn:setEnabled(true)
    self.m_color4Btn:setEnabled(true)
    self.m_color5Btn:setEnabled(true)
    if (self.m_page == 1) then
        self.m_color1Btn:setEnabled(false)
    elseif (self.m_page == 2) then
        self.m_color2Btn:setEnabled(false)
    elseif (self.m_page == 3) then
        self.m_color3Btn:setEnabled(false)
    elseif (self.m_page == 4) then
        self.m_color4Btn:setEnabled(false)
    elseif (self.m_page == 5) then
        self.m_color5Btn:setEnabled(false)
    end
end

function EquipLongjingView:onClickSite1Btn(pSender, pCCControlEvent)
    self:onRefreshData(1)
end

function EquipLongjingView:onClickSite2Btn(pSender, pCCControlEvent)
    self:onRefreshData(2)
end

function EquipLongjingView:onClickSite3Btn(pSender, pCCControlEvent)
    self:onRefreshData(3)
end

function EquipLongjingView:onClickSite4Btn(pSender, pCCControlEvent)
    self:onRefreshData(4)
end

function EquipLongjingView:onClickSite5Btn(pSender, pCCControlEvent)
    self:onRefreshData(5)
end

function EquipLongjingView:onClickHelpBtn(pSender, pCCControlEvent)
    FaqHelper:call("showSingleFAQ", "45214")
end

function EquipLongjingView:onOkBtnClick(pSender, pCCControlEvent)
    if (EquipLongjingVars.m_guideKey ~= "") then
        EquipLongjingVars.m_guideKey = ""
        CCSafeNotificationCenter:call("postNotification", GUIDE_INDEX_CHANGE, CCString:create("Longjing_Reset"))
        return
    end

    local equipCtl = EquipmentController:call("getInstance")
    local uuid = equipCtl:call("FindOnEquipBySite",6) --string
    if (uuid ~= "") then
        local minfo = equipCtl:call("getMyEquipInfoByUuid",uuid) --MyEquipmentInfo
        if not minfo then
            return
        end
        local minfo_color = minfo:call("getColor")
        local minfo_name = minfo:call("getName")
        local equipId = minfo:call("getEquipId")
        local longjing2023 = isFunOpenByKey("dragonglass_new_2023") and equipCtl:call("checkIsLongjing2023", equipId)
        if (minfo_color == self.m_page) and not longjing2023 then
            local colorName = CCCommonUtilsForLua:call("getColorName",minfo_color)
            CCCommonUtilsForLua:call( "flyHint", "", "", _lang_2("111741", colorName, getLang(minfo_name)) )
            return
        end
    end
    
    self.m_sumLongPrice = 0

    local tp = {}
    tp.first = 0 --equipId
    tp.second = 0 --number
    local function lambdaFunction(mei) --MyEquipmentInfo
        if (mei:call("getEquipId") == tp.first) then
            tp.second = tp.second + 1
        end
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(lambdaFunction) --注册handler

    local toolCtl = ToolController:call("getInstance")
    for k,v in ipairs(self.m_curList) do
        local tmpToolId = v --int
        local info = toolCtl:call("getToolInfoByIdForLua", tmpToolId) --ToolInfo

        tp.first = tonumber(info:getProperty("equipId"))
        tp.second = 0

        equipCtl:call("dumpMyEquipsForLua", handler)

        self.m_sumLongPrice = self.m_sumLongPrice + tp.second * tonumber(CCCommonUtilsForLua:call("getPropById", tostring(tmpToolId), "price_crystal")) -- info:getProperty("LongJing_price") --float/double problem
    end

    local luaFunc = function ()
        self:onYesDestroyLongEquip()
    end
    local caFunc = cc.CallFunc:create(luaFunc)
    
    YesNoDialog:call("show", _lang_1("111733", CC_ITOA(self.m_sumLongPrice)), caFunc)
end

function EquipLongjingView:onYesDestroyLongEquip()
    if (string.len(EquipLongjingVars.CurEquipUUid) > 0 ) then -- if str is not empty()
        local equipCtl = EquipmentController:call("getInstance")
        self.m_waitInterface = GameController:call("getInstance"):call("showWaitInterface1", self.m_btn)
        equipCtl:call("startSellLongEquipment", EquipLongjingVars.CurEquipUUid)
        --AdjustII:SellDragonShard
        local param = {dsId = EquipLongjingVars.CurEquipUUid, page = self.m_page}
        sendAdjustStatistic("SellDragonShard", param)
    end
end

function EquipLongjingView:onRetSellEquip(obj) -- void - ccobj
    if (self.m_waitInterface ~= nil) then
        self.m_waitInterface:call("remove")
        self.m_waitInterface = nil
    end
    self:onRefreshData(self.m_page)
    self:onRefreshCrystalData()
end

function EquipLongjingView:onRetBuyEquip(obj) -- void - ccobj
    self:onRefreshCrystalData()
    self.m_btn:setEnabled(true)
end

function EquipLongjingView:onRefreshCrystalData(  )
    local frame1 = CCLoadSprite:call("createSprite", "shuijing.png")
    local frame2 = CCLoadSprite:call("createSprite", "anshuijing.png")
    CCCommonUtilsForLua:call("setSpriteMaxSize", frame1, 40, true)
    CCCommonUtilsForLua:call("setSpriteMaxSize", frame2, 40, true)
    if not CCCommonUtilsForLua:isFunOpenByKey("dragonglass_charge") then
        self.m_rightResNode:setVisible(false)
        self.m_rightResLabel:setVisible(false)
        self.m_rPlusNode:setVisible(false)
    end
    self.m_leftResNode:removeAllChildren()
    self.m_rightResNode:removeAllChildren()
    self.m_leftResNode:addChild(frame1)
    self.m_rightResNode:addChild(frame2)
    local leftRes = GlobalData:call("shared"):call("getPlayerInfo"):getProperty("longJing")
    self.m_leftResLabel:setString(CC_CMDITOA(leftRes))
    self.m_lPlusNode:setPositionX(self.m_leftResLabel:getContentSize().width-150)
    local rightRes = ToolController:call("getToolInfoByIdForLua", 214055):call("getCNT")
    self.m_rightResLabel:setString(CC_CMDITOA(rightRes))
    self.m_rPlusNode:setPositionX(self.m_rightResLabel:getContentSize().width+100) 

    if self.isHaveLongjing2023  then
        for i = 1, 2 do
            local resId = self.longjing2023EquipIdList[1]["costItem"..i]
            if resId then
                local resCount = ToolController:call("getToolInfoByIdForLua", tonumber(resId)):call("getCNT")
                self.resLabelList[i]:setString(CC_CMDITOA(resCount))
                self.m_PlusNodeList[i]:setPositionX(self.resLabelList[i]:getContentSize().width+58)
                local picName = CCCommonUtilsForLua:getPropByIdGroup("goods",resId, "icon") .. ".png"
                local frame = CCLoadSprite:call("createSprite", picName)
                CCCommonUtilsForLua:call("setSpriteMaxSize", frame, 40, true)
                self.m_ResNodeList[i]:removeAllChildren()
                self.m_ResNodeList[i]:addChild(frame)
            end
        end
    end
    self.m_pResLj2023:setVisible(self.showLongjingRes2023)
    self.m_pResNode:setVisible(not self.showLongjingRes2023) 
end

function EquipLongjingView:onAddLResBtnClick(  )
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)

    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create("crystal"))
end

function EquipLongjingView:onAddRResBtnClick(  )
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)

    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create("214055"))
end

-- 新龙晶2023消耗获取
function EquipLongjingView:onAddResBtnClick(pSender, event)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)

    local resIdx = pSender:getTag()
    local resId = self.longjing2023EquipIdList[1]["costItem"..resIdx]
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(resId))
end

function EquipLongjingView:scrollViewDidScroll( view )
    local isHaveLongjing2023 = CCCommonUtilsForLua:call("isFunOpenByKey", "dragonglass_new_2023")  and #self.longjing2023List > 0
    if not isHaveLongjing2023 then
        self.showLongjingRes2023 = false
        return
    end
    local dy = self.m_scrollView:getContentOffset().y
    self.showLongjingRes2023 = dy <= -650
    self.m_pResLj2023:setVisible(self.showLongjingRes2023)
    self.m_pResNode:setVisible(not self.showLongjingRes2023)   
end

-------------- EquipLongjingTitle2023Cell start --------------
function EquipLongjingTitle2023Cell:create(params)
    local view = EquipLongjingTitle2023Cell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"EquipLongjingTitle2023Cell.ccbi",0,nil,true)
    if  view:initView(params) then return view end 
end 

function EquipLongjingTitle2023Cell:initView(params) 
    self.ui.m_msg1:setString(params.msg)
    return true
end 
-------------- EquipLongjingTitle2023Cell end --------------

return EquipLongjingView