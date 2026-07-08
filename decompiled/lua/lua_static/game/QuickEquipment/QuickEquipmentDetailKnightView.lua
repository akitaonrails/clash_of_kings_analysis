--[[
    一键切换：龙语
]]

local QuickEquipmentDetailKnightView = class("QuickEquipmentDetailKnightView",
    function()
        return cc.Layer:create()
    end
)
QuickEquipmentDetailKnightView.__index = QuickEquipmentDetailKnightView

local KnightGroupSize = cc.size(640, 74)
local KnightCellSize = 210
local showDescFunc
-------------------------- KnightCell start ----------------------------
local KnightCell = class("KnightCell",
    function()
        return cc.Layer:create() 
    end
)

function KnightCell:ctor(itemData, selectId, selectFunc)
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/QuickEquipmentDetailKnightCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("Lua_VipStorebuffCell loadccb Lua_GoldAdCommonCell error")
        return false
    end
    self:addChild(nodeccb)
    self.cellData = itemData
    self.m_selectId = selectId
    self.selectFunc = selectFunc

    local function onTouch(eventType, x, y)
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

    self:initData()
    return self
end

function KnightCell:initData()
    local cellData = self.cellData
    
    local kInfo = KnightTitleController:call("getKnightInfoById", cellData.knightId)
    if not kInfo then return false end

    -- self.m_msgLabel:setString(getLang("160330"))
    local name = kInfo:call("getName")
    self.m_titleLabel:setString(getLang(name))
    
    self.m_mateNode:removeAllChildren()

    if cellData.type == 2 then
        self.m_msgLabel:setString(getLang("160330"))
        local titleWidth = self.m_titleLabel:getContentSize().width
        local msgWidth = self.m_msgLabel:getContentSize().width
        local totleWidth = titleWidth + 20 + msgWidth
        self.m_titleLabel:setPositionX((KnightGroupSize.width - totleWidth + titleWidth)*0.5)
        self.m_msgLabel:setPositionX((KnightGroupSize.width + totleWidth - msgWidth)*0.5)
    else
        self.m_msgLabel:setString("")
        self.m_titleLabel:setPositionX(KnightGroupSize.width * 0.5)
    end

    local cellW = 100
    local startX = 50
    -- 龙韵石显示
    local isEnough = true
    for i, bedgeId in pairs(cellData.bedgeIdVec) do
        local node = cc.Node:create()
        local info = ToolController:call("getToolInfoByIdForLua", bedgeId)
        local iconStr = CCCommonUtilsForLua:call("getIcon", tostring(bedgeId))

        if cellData.type == 2 then --消耗石头
            iconStr = CCCommonUtilsForLua:call("getPropById", tostring(bedgeId), "icon")
            iconStr = iconStr .. "_b" .. ".png"
        end

        local icon = CCLoadSprite:call("createSprite", iconStr, CCLoadSpriteType_GOODS)
        if cellData.type == 2 then
            CCCommonUtilsForLua:setSpriteMaxSize(icon, 80, true)
        else
            CCCommonUtilsForLua:setSpriteMaxSize(icon, 90, true)
        end
        node:addChild(icon)
        local para4 = info:getProperty("para4")
        --MyPrint("para4", getLang(para4), startX)
        local label = CCLabelIF:call("create8", getLang(para4), 24, cc.size(0, 0), 1, 1)
        label:call("setColor", cc.c3b(235, 146, 0))
        tolua.cast(label, "cc.Node"):setPosition(0, -60)
        node:addChild(tolua.cast(label, "cc.Node"))
        self.m_mateNode:addChild(node)
        node:setPosition((i-1) * cellW + startX, 0)
        --未拥有的 特殊处理
        dump(cellData, "cellDatacellDatacellData")
        if info:call("getCNT") <= 0 then-- 数量不足 
            isEnough = false
            CCCommonUtilsForLua:call("setSpriteGray", icon, true)
        else
            CCCommonUtilsForLua:call("setSpriteGray", icon, false)
        end
    end

    if cellData.knightId == self.m_selectId then
        -- 已激活
        self.m_markSpr:setVisible(true)   -- 对勾
        CCCommonUtilsForLua:setButtonTitle(self.m_putBtn, getLang("160326"))        -- 取消激活
        CCCommonUtilsForLua:call("setButtonSprite", self.m_putBtn, "mail_red_btn.png")
    else
        self.m_markSpr:setVisible(false)
        CCCommonUtilsForLua:setButtonTitle(self.m_putBtn, getLang("160299"))    -- 激活
    end

    self.m_getMoreBtn:setVisible(false)
    if CCCommonUtilsForLua:isFunOpenByKey("New_user_onekey_reload_switch") then
        self.txt_lackNum:setVisible(false)
        if cellData.isUnlocked then
            self.m_getMoreBtn:setVisible(false)
            self.m_putBtn:setVisible(true)
        else
            local needNum,haveNum = QuickEquipmentController.getInstance():calculateBedgeNum(cellData.bedgeIdVec)
            Dprint("needNumneedNumneedNum ", needNum, haveNum)
            if haveNum < needNum then
                self.txt_lackNum:setVisible(true)
                self.txt_lackNum:setString(getLang("160575", CC_ITOA_K(needNum - haveNum)))
                self.m_getMoreBtn:setVisible(true)
                self.m_putBtn:setVisible(false)
                CCCommonUtilsForLua:setButtonTitle(self.m_getMoreBtn, getLang("160574"))       -- 160574=前往获得
            else
                self.m_getMoreBtn:setVisible(false)
                self.m_putBtn:setVisible(true)
            end
        end
    end
end

function KnightCell:onClickGetMoreBtn(  )
    -- 前往获取龙韵石
    local itemId = 209861
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    local view = ItemGetMethodView:create(itemId)
    PopupViewController:call("addPopupView", view)
end

function KnightCell:onClickPutBtn()
    -- 激活 
    if self.cellData.knightId == self.m_selectId then
        self.selectFunc(0)
    else
        self.selectFunc(self.cellData.knightId)
    end
end

function KnightCell:onTouchBegan(x, y)
    -- body
    self.touchType = nil
    self.touchX = x
    self.touchY = y
    if touchInside(self.m_bgNode, x, y) 
        -- and not touchInside(self.m_infoBtn, x, y) 
        then
        self.touchType = 1
        if showDescFunc then
            showDescFunc(true, self.cellData.knightId, x, y)
        end
        return true
    end
end
function KnightCell:onTouchMoved(x, y)
    if self.touchType then
        if ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 150 then
            self.touchType = nil
            if showDescFunc then
                showDescFunc(false)
            end
        end
    end
end
function KnightCell:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.m_bgNode, x, y) then
        if showDescFunc then
            showDescFunc(false)
        end
    end
end
-------------------------- KnightCell Ended ----------------------------
-------------------------- KnightGroup start ----------------------------
local KnightGroup = class("KnightGroup",
    function()
        return CCTableViewCell:new() 
    end
)
KnightGroup.__index = KnightGroup

function KnightGroup:create(param)
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/KnightBigCell_lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("Lua_VipStorebuffCell loadccb Lua_GoldAdCommonCell error")
        return false
    end
    self:addChild(nodeccb)
    self.nodeccb = nodeccb

    self.m_touchlayer = cc.Layer:create()
    self:addChild(self.m_touchlayer)

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.m_touchlayer:setTouchEnabled(true)
    self.m_touchlayer:registerScriptTouchHandler(onTouch)
    self.m_touchlayer:setSwallowsTouches(false)
    registerNodeEventHandler(self)

    self.touchOpen = param.touchOpen
    self.selectFunc = param.selectFunc

    -- self.selfServerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId")
    self:refresh(param)
    return self
end

function KnightGroup:refresh(param)
    self.itemData = param.itemData
    self.m_index = param.index
    self.m_selectId = param.selectId
    local itemData = param.itemData
    self.m_listNode:removeAllChildren()

    -- 龙语阶名称
    local rankName = KnightTitleController:call("getRankName", itemData.rank)
    self.m_titleLabel:setString(getLang(rankName))

    if itemData.openState then
        -- 开启状态
        self.m_jiantouSpr:setRotation(90)
        local curY = 0
        for i, knightData in pairs(itemData.dataList) do
            local cell = KnightCell:create(knightData, self.m_selectId, self.selectFunc)
            self.m_listNode:addChild(cell)
            cell:setPositionY(curY)
            curY = curY - KnightCellSize
        end
        self.nodeccb:setPositionY(KnightGroupSize.height - curY)
    else
        self.m_jiantouSpr:setRotation(0)
        self.nodeccb:setPositionY(KnightGroupSize.height)
    end


end

function KnightGroup:onTouchBegan(x, y)
    self.touchType = nil
    self.touchX = x
    self.touchY = y
    if touchInside(self.m_myTouchNode, x, y) then
        self.touchType = 100
        return true
    end
end

function KnightGroup:onTouchMoved(x, y)
    if self.touchType then
        if ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 150 then
            self.touchType = nil
        end
    end
end

function KnightGroup:onTouchEnded(x, y)
    if self.touchType == 100 and touchInside(self.m_myTouchNode, x, y) then
        self.touchOpen(self.m_index)
    end
end

function KnightGroup:onEnter()
end

function KnightGroup:onExit()
end
-------------------------- KnightGroup ended ----------------------------

function QuickEquipmentDetailKnightView:create(param)
	local view = QuickEquipmentDetailKnightView.new()
	if view:initView(param) == false then
		return nil
	end
  	return view
end

function QuickEquipmentDetailKnightView:initView(param)
    dump(" QuickEquipmentDetailKnightView:initView initView: ")
    self.viewSize = param.viewSize
    self.heroInfo = param.heroInfo
    self.saveBtn = param.saveBtn

    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 11, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 100, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 509, true)

    for i = 1, 3 do
        self["onTabClick"..i] = function()
            self:onTabClick(i)
        end
    end

    -- 因按钮过多，故而在此处理函数
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "QuickEquipmentDetailKnightView.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("QuickEquipmentDetailKnightView loadccb Lua_GoldAdCommonCell error")
        return false
    end
    self:setContentSize(self.viewSize)

    self:addChild(nodeccb)
    nodeccb:setPositionY(self.viewSize.height)

    local listSize = cc.size(640, self.viewSize.height + self.m_infoListNode:getPositionY())
    -- dump("listSize width:"..listSize.width.." height:"..listSize.height)
    self.m_infoListNode:setContentSize(listSize)
    -- self.m_aniContainer:setContentSize(listSize)
    -- self.m_parNode:setPositionY(0 - self.viewSize.height)
    return true
end

function QuickEquipmentDetailKnightView:onEnter()
end

function QuickEquipmentDetailKnightView:onExit()
end

function QuickEquipmentDetailKnightView:onShow()
    self:initKnightData()
    self.saveBtn:setEnabled(false)
end


function QuickEquipmentDetailKnightView:onTouchBegan(x, y)
    return true
end

function QuickEquipmentDetailKnightView:onTouchMoved(x, y)

end

function QuickEquipmentDetailKnightView:onTouchEnded(x, y)

end

function QuickEquipmentDetailKnightView:initKnightData()
    -- nil 或 空字符串 为没有龙韵石
    self.m_knightId = tonumber(QuickEquipmentController.getInstance():getSettingKnightData()) or 0
    self.m_saveKnightId = self.m_knightId

    -- "self.groupList is： " = {
    --     1 = {
    --         "openState"   = false
    --         "dataList" = {
    --             1 = {
    --                 "bedgeIdVec" = {
    --                     1 = 209861
    --                     2 = 209862
    --                 }
    --                 "knightId"   = 4300001
    --             }
    --             2 = {...}
    --             3 = {...}
    --         }
    --         "rank"       = 1
    --     }
    --     2 = {...}
    -- }
    self.groupList, self.allKnightList = QuickEquipmentController.getInstance():getKnightInfoData()
    -- 获取全部可用龙韵石
    -- dump(groupList, " knightIds is: ", 10)
    self:initDataView()
end

function QuickEquipmentDetailKnightView:initTitleData()
    self.m_descNode:setVisible(false)
    local cellData = self.allKnightList[self.m_knightId]
    self.m_itemNode:removeAllChildren()
    if cellData then
        -- 已激活某个
        local kInfo = KnightTitleController:call("getKnightInfoById", self.m_knightId)
        if not kInfo then 
            self.m_titleLabel:setString(getLang("160478"))
            return false 
        end

        -- self.m_msgLabel:setString(getLang("160330"))
        local name = kInfo:call("getName")

        local classify = kInfo:call("getClassify")
        local rankName = KnightTitleController:call("getRankName", classify)
        self.m_titleLabel:setString(getLang(rankName) .. ":"..getLang(name))

        local cellW = 100
        local startX = #cellData.bedgeIdVec * 100 / 2

        local dt = 0.2
        -- 龙韵石显示
        for i, bedgeId in pairs(cellData.bedgeIdVec) do
            local node = cc.Node:create()
            local info = ToolController:call("getToolInfoByIdForLua", bedgeId)
            local iconStr = CCCommonUtilsForLua:call("getPropById", tostring(bedgeId), "icon")
            iconStr = iconStr.."_a.png"

            local icon = CCLoadSprite:call("createSprite", iconStr, CCLoadSpriteType_GOODS)
            CCCommonUtilsForLua:setSpriteMaxSize(icon, 90, true)
            node:addChild(icon)
            local para4 = info:getProperty("para4")
            local label = CCLabelIF:call("create8", getLang(para4), 24, cc.size(0, 0), 1, 1)
            label:call("setColor", cc.c3b(235, 146, 0))
            tolua.cast(label, "cc.Node"):setPosition(0, -60)
            node:addChild(tolua.cast(label, "cc.Node"))
            self.m_itemNode:addChild(node)
            node:setPosition((i-0.5) * cellW - startX, 0)

            icon:setOpacity(0)
            CCCommonUtilsForLua:setSpriteMaxSize(icon, 90, true)
            self.m_itemNode:addChild(icon)

            local delayT = cc.DelayTime:create((i - 1) * dt)
            local fadeIn = cc.FadeIn:create(0.4)
            icon:runAction(cc.Sequence:create(delayT, fadeIn))
        end

        -- self:showDescNode(true, self.m_knightId)
    else
        -- 未激活某个
        self.m_titleLabel:setString(getLang("160478"))
    end
end

function QuickEquipmentDetailKnightView:showDescNode(beShow, knightId, x, y)
    if beShow and knightId then
        dump(" showDescNode x:"..x.." y:"..y.." knightId is: "..knightId)
        self.m_descNode:setVisible(true)
        self.m_desContenNode:removeAllChildren()

        local kInfo = KnightTitleController:call("getKnightInfoById", knightId)
        local name = kInfo:call("getName")
        self.m_desNameTxt:setString(getLang(name))

        local showDias = kInfo:getProperty("showDias")
        dump(showDias, "showDias")
        local values = kInfo:getProperty("values")
        dump(values, "values")
        local maxWidth = 320
        local labelH = 0
        local curY = 0
        local labelLeftX = 230
        for i = 1, 10 do
            if (showDias[i] and values[i]) then
                local diaLabel = cc.Label:createWithSystemFont(getLang(showDias[i]), "Helvetica", 22, cc.size(maxWidth,0))
                diaLabel:setAnchorPoint(cc.p(0, 1))
                diaLabel:setColor(cc.c3b(197, 152, 15))
                local diaSize = diaLabel:getContentSize()
                self.m_desContenNode:addChild(diaLabel)
                diaLabel:setPosition(cc.p(0 - labelLeftX, curY))

                local valueInfo = ""
                local pf = kInfo:call("getEffFormatByOrd", i)
                local pm = kInfo:call("getEffPMByOrd", i)
                if (pf == "") then
                    valueInfo = valueInfo .. pm .. tostring(values[i]) .. pf
                else
                    valueInfo = valueInfo .. pm .. string.format("%.2f", values[i]) .. pf
                end
                local valLabel = cc.Label:createWithSystemFont(valueInfo, "Helvetica", 22, cc.size(0,0), cc.TEXT_ALIGNMENT_RIGHT)
                valLabel:setAnchorPoint(cc.p(1, 1))
                valLabel:setColor(cc.c3b(65, 183, 40))
                self.m_desContenNode:addChild(valLabel)
                valLabel:setPosition(cc.p(labelLeftX, curY))

                curY = curY - diaSize.height - 10
            else
                break
            end
        end
        local height = 0 - curY + 40 + 20
        self.m_desBg:setPreferredSize(cc.size(500, height))
        self.m_descNode:setPositionY(y - self.viewSize.height + height - 120)
    else
        self.m_descNode:setVisible(false)
    end
end

function QuickEquipmentDetailKnightView:initDataView()
    self:initTitleData()
    showDescFunc = function(beShow, kid, x, y)
                    self:showDescNode(beShow, kid, x, y)
                end
    if self.m_dataListView then
        local curPos = self.m_dataListView:getContentOffset()
        self.m_dataListView:reloadData()
        self.m_dataListView:setContentOffset(curPos)
    else
        local viewSize = self.m_infoListNode:getContentSize()
        local function createFunc(index)
            local item = KnightGroup.new()
            return item:create({
                itemData = self.groupList[index + 1],
                index = index + 1,
                selectId = self.m_knightId,
                touchOpen = function (cellIndex)
                    local beOpen = false
                    for i, group in pairs(self.groupList) do
                        if i == cellIndex then
                            group.openState = not group.openState
                            beOpen = group.openState
                        else
                            group.openState = false    
                        end
                    end

                    if beOpen then
                        local offset = KnightGroupSize.height * (cellIndex - 1)
                        self.m_dataListView:reloadData()
                        local curPos = self.m_dataListView:getContentOffset()
                        self.m_dataListView:setContentOffset(cc.p(curPos.x, curPos.y + offset))
                        self.m_dataListView:checkOffsetRange()
                    else
                        self.m_dataListView:reloadData()
                    end
                end,

                selectFunc = function(selectId)
                    self.m_knightId = selectId
                    self:initDataView()
                    self.saveBtn:setEnabled(true)
                end,
            })
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                itemData = self.groupList[index + 1],
                selectId = self.m_knightId,
                index = index+1,
                })
        end

        local function _numFunc()
            return #self.groupList
        end
        local function _cellSizeFunc(view, index)
            local group = self.groupList[index + 1]
            if group.openState then
                return cc.size(KnightGroupSize.width, KnightGroupSize.height + KnightCellSize * #group.dataList)
            else
                return KnightGroupSize
            end
        end

        self.m_dataListView = require("game.utility.TableViewExt").new({
            size        = viewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            numFunc     = _numFunc,
            cellSizeFunc = _cellSizeFunc,
            cellSize    = KnightGroupSize,
        })

        self.m_infoListNode:addChild(self.m_dataListView)
    end
end

function QuickEquipmentDetailKnightView:reset()
    self.m_knightId = 0
    self:initDataView()
    self.saveBtn:setEnabled(true)
end

function QuickEquipmentDetailKnightView:saveData()
    if self:checkChanged() then
        QuickEquipmentController.getInstance():saveKnightData(self.m_knightId)
        self.m_saveKnightId = self.m_knightId
        self.saveBtn:setEnabled(false)
        CCSafeNotificationCenter:postNotification("QuickEquipment_saveData")
    end
end

function QuickEquipmentDetailKnightView:checkChanged()
    if self.m_saveKnightId == self.m_knightId then
        return false
    else
        return true
    end
end

return QuickEquipmentDetailKnightView