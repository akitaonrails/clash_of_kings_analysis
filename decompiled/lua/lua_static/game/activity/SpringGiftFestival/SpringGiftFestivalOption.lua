-- @Author:fenghaibin 
-- @Date: 2021-01-11
-- @Description: COK年货节 自选礼包

local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local SpringGiftFestivalOption = class("SpringGiftFestivalOption", cc.Layer)

local NODE_NUM = 4
local TAB_NUM = 3
function SpringGiftFestivalOption:ctor(params)
	local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(self,"SpringGiftFestivalOption.ccbi",0,viewSize,true,
    {"onClickBtnFaq","onSwitch1Click", "onSwitch2Click", "onSwitch3Click", "onBuyBtn", "onClickCehckBox"})
   
    self:initView(params)
end

function SpringGiftFestivalOption:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.SpringGiftFestival.SpringGiftFestivalMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function SpringGiftFestivalOption:initView(params)
    if table.isNilOrEmpty( params.data ) then
        return
    end
    self.m_data = params.data
    self.m_chooseNum = self:getMgrIns():getChooseNum()
    self.ui.m_shareLab:setString(getLang('9461577'))
    self.ui.m_desTxt1:setString(getLang('9461576'))
    local csize = self.ui.m_desTxt1:getContentSize()
    self.ui.m_juanSpr:setPositionX(csize.width / 2 + 20)
    self.m_selectIdxTbl = {}
    self.m_itemDataTbl = {}
    self.m_priceTbl = {}
    self.m_bullionPriceTbl = {}
    -- self.m_isCheckPreviousTbl = {}
    self.ui.m_btnBuy:setEnabled(false)
    self.payButton = Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pLabelPrice ,hideNodeName = "m_pLabelPrice",parent = self.ui})
    
    local info = self.m_data.info
    for k,v in ipairs(info) do
        local labelName = 'm_switchLabel' .. k
        local itemData = LiBaoController.getInstance():getGoldExchangeItemById(v.giftId)
        if table.isNilOrEmpty(itemData) then
            self.ui[labelName]:setString(getLang('5600250'))
        else
            table.insert(self.m_itemDataTbl, itemData)
            local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
            self.ui[labelName]:setString(newPrice)
            
            
            table.insert(self.m_priceTbl, newPrice)
            table.insert(self.m_bullionPriceTbl, itemData.dollar)
            
        end
    end
    self:getMgrIns():getRefreshViewEvent():add(self.updateView,self)
    self:getMgrIns():getRefreshOptionEvent():add(self.resetBtn,self)
    self.m_selectEvent = utils.getEventClass():new()
    self.m_selectEvent:add(self.refreshSelect,self)
    self.m_contentNodes = {self.ui.m_switchBtn1, self.ui.m_switchBtn2, self.ui.m_switchBtn3}
    self:initTableView()
    self:toggleIdx(1)

     self.ui.m_pNode107:setZOrder(99999)
end

function SpringGiftFestivalOption:toggleIdx( switchIdx )
    self.m_curIdx = switchIdx
    for i,v in ipairs(self.m_contentNodes) do
        local sprName = i == switchIdx and 'SpringGiftFestival14.png' or 'SpringGiftFestival15.png'
        v:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", sprName), CCControlStateNormal);
        local fontColor = i == switchIdx and cc.c3b(253,255,103) or cc.c3b(214,166,93)
        local labelName = 'm_switchLabel' .. i
        self.ui[labelName]:setColor(fontColor)
	end
    self:updateView()
end

function SpringGiftFestivalOption:updateView(tbl)
    if tbl then
        self.m_data = tbl
    end
    local info = self.m_data.info
    local items = info[self.m_curIdx].itemData
    local lastConfig = info[self.m_curIdx].lastConfig
    -- self.ui.m_previousNode:setVisible(not string.isNilOrEmpty(lastConfig))
    local allRowData = {}
    if not table.isNilOrEmpty(items) then
        -- table.sort(items, function(a, b)
        --     return atoi(a.itemId) > atoi(b.itemId)
        -- end)
        local function callback(cellIdx, nodeIdx)
            local curSelectData = self.m_selectIdxTbl[self.m_curIdx]
            if table.isNilOrEmpty(curSelectData) then
                return false
            end
            local selectInfo = table.find(curSelectData, function(cur)
                return cur.cellIdx == cellIdx and cur.nodeIdx == nodeIdx 
            end)
            return not table.isNilOrEmpty(selectInfo)
        end
        for _,v in ipairs(items) do
            v.selectEvent = self.m_selectEvent
            v.selectCb = callback
        end
        local rowCount = math.ceil(#items / NODE_NUM)
        for i = 1, rowCount do
            local startIdx = (i - 1) * NODE_NUM + 1
            local endIdx = i * NODE_NUM
            endIdx = endIdx > #items and #items or endIdx
            local rowData = table.sub(items, startIdx, endIdx)
            table.insert(allRowData, rowData)
        end
        self:setTableViewDataSource('m_contentTable', allRowData)
    end
    self.m_allRowData = allRowData
    self:onRefresh()
    self:resetBtn()
end

function SpringGiftFestivalOption:onSwitch1Click()
    self:toggleIdx(1)
end

function SpringGiftFestivalOption:onSwitch2Click()
    self:toggleIdx(2)
end

function SpringGiftFestivalOption:onSwitch3Click()
    self:toggleIdx(3)
end

function SpringGiftFestivalOption:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.SpringGiftFestival.SpringGiftFestivalOptionCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "SpringGiftFestivalOptionCell")
end

function SpringGiftFestivalOption:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function SpringGiftFestivalOption:onCleanup()
    self:getMgrIns():getRefreshViewEvent():remove(self.updateView,self)
    self:getMgrIns():getRefreshOptionEvent():remove(self.resetBtn,self)
    if self.m_data then
        self.m_selectEvent:remove(self.refreshSelect,self)
    end
end

function SpringGiftFestivalOption:refreshSelect(tbl)
    for i = 1, TAB_NUM do
        if i ~= self.m_curIdx then
            self.m_selectIdxTbl[i] = {}
        end
    end
    self.ui.m_btnBuy:setEnabled(false)
    self.m_selectIdxTbl[self.m_curIdx] = self.m_selectIdxTbl[self.m_curIdx] or {}
    local curSelectData = self.m_selectIdxTbl[self.m_curIdx]
    local selectInfo,idx = table.find(curSelectData, function(cur)
        return cur.cellIdx == tbl.cellIdx and cur.nodeIdx == tbl.nodeIdx 
    end)
    if table.isNilOrEmpty(selectInfo) then
        table.insert(curSelectData, 1, tbl)
        curSelectData[self.m_chooseNum+1] = nil
    else
        table.remove(curSelectData, idx)
    end
    if curSelectData and #curSelectData == self.m_chooseNum then
        local itemIds = ''
        for k,v in ipairs(curSelectData) do
            local cellIdx = tonumber(v.cellIdx) + 1
            local nodeIdx = tonumber(v.nodeIdx)
            local itemId = self.m_allRowData[cellIdx][nodeIdx].itemId
            if k == 1 then
                itemIds = itemId
            else
                itemIds = table.concat({itemIds, ';', itemId})
            end
        end
        local info = self.m_data.info
        local exchangeId = info[self.m_curIdx].giftId
        self:getMgrIns():reqResetData(exchangeId, itemIds)
    end
    self:onRefresh()
end

function SpringGiftFestivalOption:onRefresh()
    -- self.ui.m_btnBuy:setEnabled(self:isAllCanBuy())
    self.ui.m_checkBox:setVisible(self:isMatchAll())
    if self.m_priceTbl and self.m_priceTbl[self.m_curIdx] then
        local priceTxt = getLang('9461579') .. self.m_priceTbl[self.m_curIdx]
     --   CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, priceTxt)
       self.ui.m_pLabelPrice:setString(priceTxt)
      if self.payButton then 
        local  bullionPrice = math.ceil(tonumber(self.m_bullionPriceTbl[self.m_curIdx] or 0))
        self.payButton:setString(bullionPrice)
      end 

    end
end

function SpringGiftFestivalOption:isAllCanBuy()
    local curSelectData = self.m_selectIdxTbl[self.m_curIdx]
    local isSelectEnough = curSelectData and #curSelectData == self.m_chooseNum or false
    if isSelectEnough then
        for k,v in ipairs(curSelectData) do
            local cellIdx = tonumber(v.cellIdx) + 1
            local nodeIdx = tonumber(v.nodeIdx)
            local restrictNum = self.m_allRowData[cellIdx][nodeIdx].restrictNum
            local restrictItemBuyNum = self.m_allRowData[cellIdx][nodeIdx].restrictItemBuyNum
            if restrictNum and restrictItemBuyNum then
                if tonumber(restrictNum) == tonumber(restrictItemBuyNum) then
                    return false
                end
            end
        end
        return true
    end
    return false
end

function SpringGiftFestivalOption:isMatchAll()
    local curSelectData = self.m_selectIdxTbl[self.m_curIdx]
    local isSelectEnough = curSelectData and #curSelectData == self.m_chooseNum or false
    local info = self.m_data.info
    local lastConfig = info[self.m_curIdx].lastConfig
    if isSelectEnough then
        local itemTbl = string.split(lastConfig, ';')
        for k,v in ipairs(curSelectData) do
            local cellIdx = tonumber(v.cellIdx) + 1
            local nodeIdx = tonumber(v.nodeIdx)
            local itemId = self.m_allRowData[cellIdx][nodeIdx].itemId
            local itemInfo,nIdx = table.find(itemTbl, function(cur)
                return cur == itemId
            end)
            if string.isNilOrEmpty(itemInfo)  then
                return false
            end
        end
        return true
    end
    return false
end

function SpringGiftFestivalOption:onBuyBtn(pSender)
    if utils.delayClickBtn( pSender, 0.5, true ) then
        return
    end
    local info = self.m_data.info
    local exchangeId = info[self.m_curIdx].giftId
    LiBaoController.getInstance():callPayment(exchangeId)
end

function SpringGiftFestivalOption:onClickCehckBox(pSender)
    if utils.delayClickBtn( pSender, 0.1, true ) then
        return
    end
    local info = self.m_data.info
    local lastConfig = info[self.m_curIdx].lastConfig
    if not self:isMatchAll() then
        for i = 1, TAB_NUM do
            self.m_selectIdxTbl[i] = {}
        end
    end
    if not string.isNilOrEmpty(lastConfig) and not table.isNilOrEmpty(self.m_allRowData) then
        local itemTbl = string.split(lastConfig, ';')
        for k,v in ipairs(self.m_allRowData) do
            local cIdx = k - 1
            for k2, v2 in ipairs(v) do
                local itemInfo = table.find(itemTbl, function(cur)
                    return cur == v2.itemId
                end)
                if itemInfo then
                    self.m_selectEvent:emit({ cellIdx = cIdx, nodeIdx = k2 })
                end
            end
        end
    end
end

function SpringGiftFestivalOption:resetBtn()
    self.ui.m_btnBuy:setEnabled(self:isAllCanBuy())
end

return SpringGiftFestivalOption