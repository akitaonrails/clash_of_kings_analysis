
local AlchemyWorkShopIllustratedView = class("AlchemyWorkShopIllustratedView", cc.Layer)
local AwsCtl = require("game.workShop.Alchemy2024.AlchemyWorkShopCtl"):getInstance()
local NUM_CELLS = 5
local CELL_WIDTH = 123
local CELL_HEIGHT = 123

function AlchemyWorkShopIllustratedView:create(viewSize)
    local view = AlchemyWorkShopIllustratedView.new()
    Drequire("game.workShop.Alchemy2024.AlchemyWorkShopIllustratedView_ui"):create(view, 0)
	if view:initView(viewSize) == false then
		return nil
	end
  	return view
end

function AlchemyWorkShopIllustratedView:initView(viewSize)
    self.selectIndex = 1
    self:setContentSize(viewSize)
    self:initTableView()
    self:refreshView()
end

function AlchemyWorkShopIllustratedView:onEnter()
    gNotifierCenter:listen("AlchemyWorkShopProduceView:refreshView", self.refreshView, self)
    registerScriptObserver(self, self.refreshView, MSG_TOOL_CHANGE)
    self:refreshView()
end

function AlchemyWorkShopIllustratedView:onExit()
    gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function AlchemyWorkShopIllustratedView:onClickBtnGet(pSender, event)
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	local view = ItemGetMethodView:create(self.activationItemId)
	PopupViewController:call("addPopupView", view)
end

function AlchemyWorkShopIllustratedView:onClickBtnActive(pSender, event)
    self.ui.m_btnActive:setEnabled(false)
	AwsCtl:reqActivation(self.formulaId)
end

function AlchemyWorkShopIllustratedView:onClickBtnIsActive(pSender, event)
	
end

function AlchemyWorkShopIllustratedView:onClickBtnDecompose(pSender, event)
    local tag = pSender:getTag()
    local isOneOp = tag == 1
    local params = {}
    params.title = getLang('52791971')
    params.descStr = getLang('52791972')
    local showData,decomposeGetArr = self:getDecomposeData(isOneOp)
    params.showData = showData
    params.decomposeGets = decomposeGetArr

    local formulaId = isOneOp and self.formulaId or nil
    local function okCallBack( )
        AwsCtl:reqDecompose(formulaId)
    end
    local view = Drequire("game.workShop.Alchemy2024.AlchemyWorkShopDecomposeConfirmView"):create(params, okCallBack)
    PopupViewController:addPopupView(view)
end

function AlchemyWorkShopIllustratedView:refreshView()
    local data = AwsCtl.model:getAllIllustratedData()
    for k, v in ipairs (data or {}) do
        v.parentIns = self
        v.showDetail = true
    end
    self.showData = data
    self:setSelectedIndex(self.selectIndex)
end

function AlchemyWorkShopIllustratedView:initTableView()
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.ui.m_listView:removeAllChildren()
    local size = self.ui.m_listView:getContentSize()
    self.m_tableView = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listView:addChild(self.m_tableView)

    self.m_tableView:reloadData()
end

function AlchemyWorkShopIllustratedView:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.showData) then
        return
    end
    local luaIdx = idx + 1
    if luaIdx > #self.showData then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.workShop.Alchemy2024.AlchemyWorkShopIllustratedCell"):create() 
    end
    local params = self.showData[luaIdx]
    cell:refreshCell(params, idx)
    return cell
end


function AlchemyWorkShopIllustratedView:numberOfGridsInCell()
    return NUM_CELLS
end

function AlchemyWorkShopIllustratedView:gridSizeForTable(tab, idx)
    return CELL_WIDTH, CELL_HEIGHT
end

function AlchemyWorkShopIllustratedView:numberOfCellsInTableView()
    return (self.showData and #self.showData ~= 0) and math.ceil(#self.showData / NUM_CELLS) or 1
end

function AlchemyWorkShopIllustratedView:setSelectedIndex(index)
    self.selectIndex = index
    
    if table.isNilOrEmpty(self.showData) then
        self.ui.m_ndoeBottomInfo:setVisible(false)
    else
        self.ui.m_ndoeBottomInfo:setVisible(true)
        for k, v in ipairs (self.showData) do
            v.isSelected = k == self.selectIndex
        end
        local bottomData = self.showData[index]
        self.formulaId = bottomData.info.id
        local activationItemId,activationItemNum = self:getActivationsItem(bottomData.info)
        self.activationItemId = activationItemId
        self.ui.m_lblName:setString(getLang(bottomData.info.name))
        self.ui.m_btnGet:setVisible(false)
        self.ui.m_btnActive:setVisible(false)
        self.ui.m_btnIsActive:setVisible(false)
        self.ui.m_btnDecompose:setVisible(false)
        self.ui.m_btnQuickDecompose:setVisible(false)
        self.ui.m_nodeGet:removeAllChildren()
        self.ui.m_nodeNeed:removeAllChildren()
        AwsCtl:addAlchemyItemNode(self.ui.m_nodeGet, bottomData.info.itemIds, 0, 0)
        AwsCtl:addAlchemyItemNode(self.ui.m_nodeNeed, bottomData.info.makeMaterials, 1, 0)
        self:setMakeName(bottomData.info.itemIds)
        self.ui.m_btnActive:setVisible(bottomData.state == "0")
        self.ui.m_btnActive:setEnabled(bottomData.num > 0)
        self:setActiveCost(bottomData, activationItemId, activationItemNum)  
        if bottomData.num == 0 then
            self.ui.m_btnIsActive:setVisible(bottomData.state == "1")
        else
            self.ui.m_btnDecompose:setVisible(bottomData.state == "1")
            self.ui.m_btnQuickDecompose:setVisible(bottomData.state == "1")
        end
    end
    local offest = self.m_tableView:getContentOffset()
    self.m_tableView:reloadData()
    if offest.y <= 0 then
        self.m_tableView:setContentOffset(cc.p(offest.x,offest.y))
    end
end

function AlchemyWorkShopIllustratedView:getActivationsItem(info)
    local activationsStr = info.activations
    if string.isNilOrEmpty(activationsStr) then
        return nil
    end
    local info = string.split(activationsStr, ";")
    local itemId = atoi(info[1])
    local itemNum = atoi(info[2])
    return itemId, itemNum
end

function AlchemyWorkShopIllustratedView:setActiveCost(bottomData, costItemId, itemNeedNum)
    self.ui.m_costNode1:setVisible(bottomData.state == "0")
    if bottomData.state ~= "0" or not costItemId then
        return
    end 
    local count = bottomData.num
    local iconNode = self.ui.m_item1
    local itemData = {type = 0,itemId = costItemId}
    LibaoCommonFunc.createItemInfoShow(itemData, iconNode, 60, nil, nil, nil, true)
    iconNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
    self:setCostlbNum(count,itemNeedNum,costItemId,self.ui.m_costlbNode1,"m_costLabel1") 
end

function AlchemyWorkShopIllustratedView:setCostlbNum(count, itemNeedNum, costItemId, lbCostNode, lbName)
    local text1 = CC_ITOA_2K(count)
	self.ui[lbName.."_0"]:setString(text1)
	self.ui[lbName.."_0"]:setColor(count>= itemNeedNum and cc.GREEN or cc.RED)
	local str = string.format("/%s",CC_CMDITOA(atoi(itemNeedNum)))
	self.ui[lbName.."_1"]:setString(str)
	local tempLb1 = cc.Label:createWithSystemFont(text1, "Helvetica", 18)
	local tempLb2 = cc.Label:createWithSystemFont(str, "Helvetica", 18)
    local width = tempLb1:getContentSize().width - tempLb2:getContentSize().width
	lbCostNode:setPositionX(width*0.5+13)
end

-- 获得分解数据和获得
function AlchemyWorkShopIllustratedView:getDecomposeData(isOne)
    local data = {}
    local decomposeGetArr = {}
    local function getOneData(v)
        local temp = {
            state = v.state,
            num = v.num,
            info = v.info,
            itemId = v.itemId,
            showDetail = true,
        }
        return temp
    end

    local function getOneDecompose(getArr, v)
        local str = v.info.decompose
        if string.isNilOrEmpty(str) then
            return getArr
        end
        local iconNum = string.split(str, ";")
        local decomposeGetItemId = tonumber(iconNum[1])
        local decomposeNum = tonumber(iconNum[2])
        local toolInfo = ToolController:call("getToolInfoForLua", tonumber(v.itemId))
        local count = toolInfo and toolInfo:call("getCNT") or 0

        local num = decomposeNum * count
        local curCount = getArr[decomposeGetItemId] or 0
        getArr[decomposeGetItemId] = curCount + num
        return getArr
    end

	if isOne then
        local v = self.showData[self.selectIndex]
        local oneData = getOneData(v)
        table.insert(data, oneData)
        decomposeGetArr = getOneDecompose(decomposeGetArr, oneData)
    else
        local maxNum = AwsCtl.model:getMaxDecomposeNum()
        local count = 0
        for index, value in ipairs(self.showData or {}) do
            if value and value.state == "1" and atoi(value.num) > 0 and count<maxNum then
                local _oneData = getOneData(value)
                table.insert(data, _oneData)
                decomposeGetArr = getOneDecompose(decomposeGetArr, _oneData)
                count = count + 1
            end
        end
    end
    local str = ""
    for id, value in pairs(decomposeGetArr) do
        local oneStr = string.format("%d;%d",id,value)
        local preStr = string.isNilOrEmpty(str) and "" or "|"
        str = str..preStr..oneStr
    end
    return data,str
end

function AlchemyWorkShopIllustratedView:setMakeName(str)
    if string.isNilOrEmpty(str) then
        return
    end
    local arr = string.splitNSep(str, "|;") or {}
    for _, v in ipairs(arr) do
        self.ui.m_lbItemName:setString(getLang(CCCommonUtilsForLua:getPropByIdGroup("goods",v[1], "name")))
        break
    end
end

return AlchemyWorkShopIllustratedView