local MonthCardNewGroupListCell = class("MonthCardNewGroupListCell",
    function()
        return cc.Layer:create()
    end
)
MonthCardNewGroupListCell.__index = MonthCardNewGroupListCell

local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
local LibaoGroupShowView = Drequire("game.LiBao.LibaoGroupShowView")

local LuaGoldExchangeCommonCell = Drequire("game.LiBao.LuaGoldExchangeCommonCell")

-------------------------------- 可选月卡数据信息显示Cell Start --------------------------------
local MonthCardGroupItemCell = class("MonthCardGroupItemCell", function ()
    return cc.Layer:create()
end)
local downOffset = 20
function MonthCardGroupItemCell:ctor(params)
    local ccbiURL = ""
    ccbiURL = "ccbi/MonthCardShowCell.ccbi"
    local  proxy = cc.CCBProxy:create()
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        return false
    end
    self:addChild(nodeccb)
    self.itemData = params.itemData
    self.viewSize = params.viewSize
    self.index = params.index
    -- registerNodeEventHandler(self)

    self.m_groupLabel:setString(getLang("9450000", self.index))
    local listNodePosY = self.m_listNode:getPositionY()
    local groupList = params.itemData
    local groupHeight = 0
    self.cellList = {}
    -- for i = #groupList, 1, -1 do
    for i = 1, #groupList do
        local group_item = groupList[i]
        local cell = LuaGoldExchangeCommonCell.new({itemData = group_item, showType = 2})
        self.m_listNode:addChild(cell)
        cell:refresh({itemData = group_item})
        local cellSize = cell:getContentSize()
        cell:setPositionY(0 - i*cellSize.height)
        groupHeight = groupHeight + cellSize.height
        self.cellList[i] = cell
    end
    local height = groupHeight - listNodePosY + downOffset

    local listViewSize = cc.size(self.viewSize.width, height)
    self.m_bg1Sprite:setContentSize(listViewSize)
    self.m_bg2Sprite:setContentSize(cc.size(self.viewSize.width-10, height - 10))
    self:setContentSize(listViewSize)


    height = height + 20
    local showBg = CCLoadSprite:call("createScale9Sprite", "bg_grey.png")
    showBg:setContentSize(cc.size(listViewSize.width, height))
    showBg:setPosition(cc.p(listViewSize.width*0.5, - height*0.5))
    self.m_sizeNode:addChild(showBg, -1)

    local showColorBg = CCLoadSprite:call("createScale9Sprite", "scale9ColorFrame.png")
    showColorBg:setContentSize(cc.size(listViewSize.width, height))
    showColorBg:setPosition(cc.p(listViewSize.width*0.5, 0- height*0.5))
    local cbf1 = cc.blendFunc(gl.SRC_ALPHA, gl.ONE) --GL_ONE, can't find
    showColorBg:setBlendFunc(cbf1)
    
    showColorBg:setColor(cc.c3b(255, 191, 54))
    self.m_sizeNode:addChild(showColorBg)
    showColorBg:setVisible(false)
    self.showColorBg = showColorBg
    self.touchNode = self.m_bg1Sprite
end
-------------------------------- 可选月卡数据信息显示Cell Ended --------------------------------

function MonthCardNewGroupListCell:ctor(itemData, viewSize)
    registerNodeEventHandler(self)
  	registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)

    -- 月卡数据
  	self.m_data = itemData
    self.viewSize = viewSize
  	self:initViewData()
    return true
end

function MonthCardNewGroupListCell:onEnter()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function MonthCardNewGroupListCell:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function MonthCardNewGroupListCell:onTouchBegan(x, y)
	self.touchType = 0
    for key, nodeList in pairs(self.groupNodeList) do
        if touchInside(nodeList.touchNode, x, y) then
            self.touchType = key
            self.touchX = x
            self.touchY = y
            self.touchMoved = false
            break
        end
    end

	return true
end
function MonthCardNewGroupListCell:onTouchMoved(x, y)
    if self.touchType > 0 then
        if not self.touchMoved and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 200 then
            self.touchMoved = true
        end
    end
end

function MonthCardNewGroupListCell:onTouchEnded(x, y)
	if self.touchType > 0 and self.touchMoved == false then
        self:touchSelectGroup(self.touchType)
	end
end

function MonthCardNewGroupListCell:update(dt)

end

function MonthCardNewGroupListCell:initViewData()
    local itemData = self.m_data
    self:setContentSize(self.viewSize)
    local baseNode = cc.Node:create()
    self:addChild(baseNode)
    -- dump(itemData, "MonthCardNewGroupListCell:initViewData is:", 10)
    local height = 0
    -- local options = itemData.monthData.options
    local tbl = self:getGroupItemList(itemData.monthData.options)
    self.groupNodeList = {}
    for i, optionData in pairs(tbl) do
        local cell = MonthCardGroupItemCell.new({
            itemData = optionData,
            viewSize = self.viewSize, 
            index = i,
            })
        baseNode:addChild(cell)
        local size = cell:getContentSize()
        cell:setPositionY(0 - height)
        height = height + size.height + 20
        self.groupNodeList[i] = cell
    end
    baseNode:setPositionY(height)
    self:setContentSize(cc.size(self.viewSize.width, height))

    self:touchSelectGroup()
end

function MonthCardNewGroupListCell:touchSelectGroup(index)
    if index == nil then
        index = LibaoCommonFunc.getGroupIndexById(self.m_data.monthData.mItemId)
        self.initIndex = index
    end
    if self.selectGroupIndex ~= index then
        if self.selectGroupIndex then
            self.groupNodeList[self.selectGroupIndex].showColorBg:setVisible(false)
        end
        self.groupNodeList[index].showColorBg:setVisible(true)
        self.selectGroupIndex = index
        self.m_data.selectGroupIndex = index
    end
end

function MonthCardNewGroupListCell:onClickCostBtn()
    if self.selectGroupIndex then
        
        if self.selectGroupIndex ~= self.initIndex then
            LibaoCommonFunc.setGroupIndexById(self.m_data.monthData.mItemId, self.selectGroupIndex)
        end

        LuaController:call("callPayment", self.m_data.monthData.mItemId, self.selectGroupIndex-1)

        PopupViewController:call("removePopupView", self)
    end
end

function MonthCardNewGroupListCell:getGroupItemList(options)
    local itemList = {}
    
    for key, rewardList in pairs(options) do
        local itemTmpList = {}
        for _, reward in pairs(rewardList) do
            local newTbl = {}
            newTbl.type = 0
            local rewardType = tonumber(reward.type)
            if rewardType == RewardTypeConfig.R_GOODS then
                newTbl.itemId = reward.value.id
                newTbl.num = reward.value.num
            elseif rewardType == RewardTypeConfig.R_EQUIP then
                newTbl.itemId = reward.value.id
                newTbl.num = reward.value.num
                newTbl.type = 1
            else
                newTbl.num = reward.value
                newTbl.itemId = reward.type
            end
            itemTmpList[#itemTmpList + 1] = newTbl
        end
        itemList[key] = itemTmpList
    end
    -- local num = #itemList
    -- for i = num + 1, num * 2 do
    --     itemList[i] = clone(itemList[i - num])
    -- end
    return itemList
end

--------------------------------------------- 月卡模块End ---------------------------------------------------------
return MonthCardNewGroupListCell



