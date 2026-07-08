
local AlchemyWorkShopProduceView = class("AlchemyWorkShopProduceView", cc.Layer)
local AwsCtl = require("game.workShop.Alchemy2024.AlchemyWorkShopCtl"):getInstance()
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function AlchemyWorkShopProduceView:create(viewSize)
    local view = AlchemyWorkShopProduceView.new()
    Drequire("game.workShop.Alchemy2024.AlchemyWorkShopProduceView_ui"):create(view, 0)
	if view:initView(viewSize) == false then
		return nil
	end
  	return view
end

function AlchemyWorkShopProduceView:initView(viewSize)
    self.toMakeArr = {}
    self:setContentSize(viewSize)
    self:initTableView()
    AwsCtl:reqGetData()
end

function AlchemyWorkShopProduceView:onEnter()
    gNotifierCenter:listen("AlchemyWorkShopProduceView:refreshView", self.refreshView, self)
    gNotifierCenter:listen("AlchemyWorkShopProduceView:selectFomula", self.selectFomula, self)
    gNotifierCenter:listen("AlchemyWorkShopProduceView:makeFomula", self.updMakeFomula, self)
    gNotifierCenter:listen("AlchemyWorkShopProduceView:unSelectFomula", self.unSelectFomula, self)
    gNotifierCenter:listen("AlchemyWorkShopProduceView:openFormula", self.openFormula, self)
end

function AlchemyWorkShopProduceView:onExit()
    gNotifierCenter:ignoreScope(self)
end

function AlchemyWorkShopProduceView:refreshView()
    self.showData = AwsCtl.model:getProduceData()
    for k1, v1 in pairs(self.showData) do
        for k2, v2 in pairs(v1) do
            if self.toMakeArr[k1] and self.toMakeArr[k1][k2] and atoi(v2.queue.updateTime) == 0 then
                v2.queue.itemObj = self.toMakeArr[k1][k2]
            end
        end
    end
    self:setTableViewDataSource('m_listView', self.showData)
end

function AlchemyWorkShopProduceView:updMakeFomula(tbl)
    if tbl.infoDic and tbl.infoDic.qid then
        local qid = tbl.infoDic.qid
        local index1 = math.floor((atoi(qid) + 1)/ 2)
        local index2 = atoi(qid) % 2 == 0 and 2 or 1
        self.toMakeArr[index1]["d_" .. index2] = {}
    end
end

function AlchemyWorkShopProduceView:selectFomula(tbl)
    local index1 = math.floor((atoi(tbl.qid) + 1)/ 2)
    local index2 = atoi(tbl.qid) % 2 == 0 and 2 or 1
    local itemObj = {
        itemId = tbl.formulaId,
        count = tbl.num
    }
    if self.showData[index1] then
        self.showData[index1]["d_" .. index2].queue.itemObj = itemObj
        if not self.toMakeArr[index1] then
            self.toMakeArr[index1] = {}
        end
        self.toMakeArr[index1]["d_" .. index2] = itemObj
    end
    self.ui.m_listView:reloadData()
    -- self:setTableViewDataSource('m_listView', self.showData)
end

function AlchemyWorkShopProduceView:unSelectFomula(tbl)
    local index1 = math.floor((atoi(tbl.qid) + 1)/ 2)
    local index2 = atoi(tbl.qid) % 2 == 0 and 2 or 1
    if self.showData[index1] then
        self.showData[index1]["d_" .. index2].queue.itemObj = {}
        self.toMakeArr[index1]["d_" .. index2] = {}
    end
    self.ui.m_listView:reloadData()
end

function AlchemyWorkShopProduceView:getFilterArr()
    local filterArr = {} 
    for k1, v1 in pairs(self.showData) do
        for k2, v2 in pairs(v1) do
            if type(v2) == "table" and v2.queue and not table.isNilOrEmpty(v2.queue.itemObj) then
                filterArr[v2.qid] = v2.queue.itemObj
            end
        end
    end
    return filterArr
end

function AlchemyWorkShopProduceView:openFormula(qid)
    local arr = self:getFilterArr()
    local view = Drequire("game.workShop.Alchemy2024.AlchemyWorkShopFormulaView"):create(qid, arr)
    PopupViewController:addPopupView(view)
end

function AlchemyWorkShopProduceView:initTableView()
    TableViewSmoker:createView(self.ui, "m_listView", 
    "game.workShop.Alchemy2024.AlchemyWorkShopProduceCell", 1, 5, "AlchemyWorkShopProduceCell")
end

function AlchemyWorkShopProduceView:cellSizeForTable(table, index)
    if self.showData[index+1].cellType == 1 then
        return 640, 214
    end
    return 640,470
end

function AlchemyWorkShopProduceView:setTableViewDataSource(tvName, data)
    local offset = self.ui.m_listView:getContentOffset()
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
    if not self.m_hadInit then
        self.m_hadInit = true
    else
        self.ui.m_listView:setContentOffset(offset)
    end
end

return AlchemyWorkShopProduceView