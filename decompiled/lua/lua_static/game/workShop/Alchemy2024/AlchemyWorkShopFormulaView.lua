-- 选择配方界面
local AlchemyWorkShopFormulaView = class("AlchemyWorkShopFormulaView", function()
    return PopupBaseView:create()
end
)
local AwsCtl = require("game.workShop.Alchemy2024.AlchemyWorkShopCtl"):getInstance()
local NUM_CELLS = 5
local CELL_WIDTH = 126
local CELL_HEIGHT = 126

function AlchemyWorkShopFormulaView:create(qid, filterArr)
    local view = AlchemyWorkShopFormulaView.new()
    Drequire("game.workShop.Alchemy2024.AlchemyWorkShopFormulaView_ui"):create(view, 0)
	if view:initView(qid,filterArr) == false then
		return nil
	end
  	return view
end

function AlchemyWorkShopFormulaView:initView(qid,filterArr)
    self.qid = qid
    self.filterArr = filterArr
    self.selectType = 2
    self.selectIndex = 1
    self:initTableView()
    self:refreshView()
end

function AlchemyWorkShopFormulaView:onEnter()
    
end

function AlchemyWorkShopFormulaView:onExit()
    
end

function AlchemyWorkShopFormulaView:onPopupReturnClick()
    PopupViewController:call("removePopupView", self)
end

function AlchemyWorkShopFormulaView:onTipBtnClick()
    LuaController:call("showFAQ","45339")
end

function AlchemyWorkShopFormulaView:onClickBtnGet(pSender, event)
    local function okCallBack(tbl)
        gNotifierCenter:trigger("AlchemyWorkShopProduceView:selectFomula", tbl)
        self:onPopupReturnClick()
    end

    local data = {
        formulaId = self.formulaId,
        qid = self.qid,
    }
    local view = Drequire("game.workShop.Alchemy2024.AlchemyWorkShopMakeSelectNumView"):create(data, okCallBack)
    PopupViewController:addPopupView(view)
end

function AlchemyWorkShopFormulaView:getGrayState(formulaId)
	for key, value in pairs(self.filterArr) do
        if value.itemId == formulaId then
            return true
        end
    end
    return false
end

function AlchemyWorkShopFormulaView:refreshView()
    local canSameMake = CCCommonUtilsForLua:isFunOpenByKey("alchemy_workshop_samemake")
    local records = AwsCtl.model.records or {}
    local data1 = {}
    for k, value in ipairs (records or {}) do
        local v = {}
        v.formulaId = value.formulaId
        v.num = -1 
        v.parentIns = self
        v.info = AwsCtl.model:getFormulaConfigById(v.formulaId)
        -- v.itemType = 1
        v.itemId = string.split(v.info.activations, ";")[1]
        v.isSelected = false
        v.selectType = 1
        v.time = value.time
        if not canSameMake then 
            v.isGray = self:getGrayState(value.formulaId)
        end
        table.insert(data1, v)
    end
    table.sort(data1, function (a,b)
        return atoi(a.time) > atoi(b.time)
    end)
    self.showData1 = data1
    self.m_tableView1:reloadData()

    self.showData2 = {}
    local data2 = AwsCtl.model:getAllIllustratedData()
    for k, value in ipairs (data2 or {}) do
        if value.state == "1" then
            local v = {}
            v.num = -1 
            v.state = value.state
            v.info = value.info
            v.itemId = value.itemId
            v.parentIns = self
            if not canSameMake then 
                v.isGray = self:getGrayState(value.info.id)
            end
            table.insert(self.showData2, v)
        end
    end
    self:setSelectedIndex(self.selectIndex, self.selectType)
end

function AlchemyWorkShopFormulaView:initTableView()
    local delegate1 = {}
    delegate1.gridAtIndex = function(tab, idx) return self:gridAtIndex1(tab, idx) end
    delegate1.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView1(tab) end
    delegate1.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell1(tab) end
    delegate1.gridSizeForTable = function(tab, idx) return self:gridSizeForTable1(tab, idx) end
    self.ui.m_listNode1:removeAllChildren()
    local size = self.ui.m_listNode1:getContentSize()
    self.m_tableView1 = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView1:setDelegate(delegate1)
    self.m_tableView1:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_tableView1:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listNode1:addChild(self.m_tableView1)
    self.m_tableView1:reloadData()

    local delegate2 = {}
    delegate2.gridAtIndex = function(tab, idx) return self:gridAtIndex2(tab, idx) end
    delegate2.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView2(tab) end
    delegate2.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell2(tab) end
    delegate2.gridSizeForTable = function(tab, idx) return self:gridSizeForTable2(tab, idx) end
    self.ui.m_listNode2:removeAllChildren()
    local size = self.ui.m_listNode2:getContentSize()
    self.m_tableView2 = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView2:setDelegate(delegate2)
    self.m_tableView2:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView2:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listNode2:addChild(self.m_tableView2)
    self.m_tableView2:reloadData()
end

function AlchemyWorkShopFormulaView:gridAtIndex1(tab, idx)
    if table.isNilOrEmpty(self.showData1) then
        return
    end
    local luaIdx = idx + 1
    if luaIdx > #self.showData1 then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.workShop.Alchemy2024.AlchemyWorkShopIllustratedCell"):create() 
    end
    local params = self.showData1[luaIdx]
    cell:refreshCell(params, idx)
    return cell
end


function AlchemyWorkShopFormulaView:numberOfGridsInCell1()
    return 1
end

function AlchemyWorkShopFormulaView:gridSizeForTable1(tab, idx)
    return CELL_WIDTH, CELL_HEIGHT
end

function AlchemyWorkShopFormulaView:numberOfCellsInTableView1()
    return (self.showData1 and #self.showData1 ~= 0) and #self.showData1
end

function AlchemyWorkShopFormulaView:gridAtIndex2(tab, idx)
    if table.isNilOrEmpty(self.showData2) then
        return
    end
    local luaIdx = idx + 1
    if luaIdx > #self.showData2 then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.workShop.Alchemy2024.AlchemyWorkShopIllustratedCell"):create() 
    end
    local params = self.showData2[luaIdx]
    cell:refreshCell(params, idx)
    return cell
end


function AlchemyWorkShopFormulaView:numberOfGridsInCell2()
    return NUM_CELLS
end

function AlchemyWorkShopFormulaView:gridSizeForTable2(tab, idx)
    return CELL_WIDTH, CELL_HEIGHT
end

function AlchemyWorkShopFormulaView:numberOfCellsInTableView2()
    return (self.showData2 and #self.showData2 ~= 0) and math.ceil(#self.showData2 / NUM_CELLS) or 1
end

function AlchemyWorkShopFormulaView:setSelectedIndex(index, type)
    self.selectIndex = index
    self.selectType = type

    local useShowData = self.showData2
    local useTableView = self.m_tableView2
    local freeShowData = self.showData1
    local freeTableView = self.m_tableView1
    if type == 1 then
        useShowData = self.showData1
        useTableView = self.m_tableView1
        freeShowData = self.showData2
        freeTableView = self.m_tableView2
    end
    
    local makeMaterials = {}
    local bottomData = {}
    if table.isNilOrEmpty(useShowData) then
        self.ui.m_ndoeBottomInfo:setVisible(false)
    else
        for k, v in ipairs (freeShowData) do
            v.isSelected = false
        end
        freeTableView:reloadData()

        self.ui.m_ndoeBottomInfo:setVisible(true)
        for k, v in ipairs (useShowData) do
            v.isSelected = k == self.selectIndex
            v.selectType = self.selectType
        end
        bottomData = useShowData[index]
        self.formulaId = bottomData.info.id
        self.ui.m_lblName:setString(getLang(bottomData.info.name))
        makeMaterials = bottomData.info.makeMaterials
        self.ui.m_nodeGet:removeAllChildren()
        self.ui.m_nodeNeed:removeAllChildren()
        AwsCtl:addAlchemyItemNode(self.ui.m_nodeGet, bottomData.info.itemIds, 0, 0)
        AwsCtl:addAlchemyItemNode(self.ui.m_nodeNeed, makeMaterials, 1, 0)
        self:setMakeName(bottomData.info.itemIds)
    end
    local offest = useTableView:getContentOffset()
    useTableView:reloadData()
    if offest.y <= 0 then
        useTableView:setContentOffset(cc.p(offest.x,offest.y))
    end

    self:checkCost(makeMaterials, 0, bottomData)
end

function AlchemyWorkShopFormulaView:checkCost(makeMaterials,itemType,bottomData)
    local items,fullState = AwsCtl:getAlchemyItems(makeMaterials, itemType, bottomData)
	if not table.isNilOrEmpty(bottomData) and bottomData.isGray == true then 
        fullState = false
    end
    self.ui.m_btnGet:setEnabled(fullState)
end

function AlchemyWorkShopFormulaView:setMakeName(str)
    if string.isNilOrEmpty(str) then
        return
    end
    local arr = string.splitNSep(str, "|;") or {}
    for _, v in ipairs(arr) do
        self.ui.m_lbItemName:setString(getLang(CCCommonUtilsForLua:getPropByIdGroup("goods",v[1], "name")))
        break
    end
end

return AlchemyWorkShopFormulaView