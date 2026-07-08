-- @Author:fenghaibin 
-- @Date: 2020-07-15
-- @Description: 神秘宝箱详细信息页面
local MysteryBoxRwdListView = class("MysteryBoxRwdListView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function MysteryBoxRwdListView:create(data)
    local view = MysteryBoxRwdListView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"MysteryBoxRwdListView.ccbi",0,viewSize,true,
        {"onOkBtnClick"})
    if view:initView(data) then
        return view
    end
end

function MysteryBoxRwdListView:initView(data)
    self.m_data = data
    self:registerTouchFuncs()
    self:initData()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOk, getLang("101274"))
    self:initTableView()
    self:refreshView(self.m_listData)
	return true
end

function MysteryBoxRwdListView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_tableNode", 
		"game.MysteryBox.MysteryBoxRwdListCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
		3, "MysteryBoxRwdListCell")
end

function MysteryBoxRwdListView:refreshView(data)
    self:setTableViewDataSource("m_tableNode", data)
end

function MysteryBoxRwdListView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function MysteryBoxRwdListView:initData()
    local itemId = self.m_data.itemId
    local xmlBoxItemsData = CCCommonUtilsForLua:getGroupByKey("mystery_box_rate")
    local curBoxData = table.findAll(xmlBoxItemsData, function (cur)
        return cur.box_item_id == itemId
    end)
    local listData = {}
    for _,v in ipairs(curBoxData) do
        local find_data = table.find(listData, function (cur)
            return cur.goupInfo and cur.goupInfo.id == v.group_id
        end)
        if table.isNilOrEmpty(find_data) then
            local tmp_data = {}
            local goupInfo = CCCommonUtilsForLua:getPropDictByIdGroup("mystery_box_group", v.group_id)
            tmp_data.goupInfo = goupInfo
            tmp_data.items = {}
            table.insert(tmp_data.items, v)
            table.insert(listData, tmp_data)
        else
            table.insert(find_data.items, v)
        end
    end
    table.sort(listData, function (a, b)
        return a.goupInfo and b.goupInfo and atoi(a.goupInfo.index) < atoi(b.goupInfo.index)
    end)
    self.m_listData = listData
end

function MysteryBoxRwdListView:cellSizeForTable(tab, idx)
    local width, height = 640, 100
    local item_data = self.m_listData[idx+1] and self.m_listData[idx+1].items
    local itemNum = item_data and #item_data
    height = height + itemNum * 74
    return width, height
end

function MysteryBoxRwdListView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function MysteryBoxRwdListView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBG, x, y) then
        self.touchType = 1
    end
    return true
end

function MysteryBoxRwdListView:onTouchMoved(x, y)

end

function MysteryBoxRwdListView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBG, x, y)==false then
        self:closeSelf()
    end
end

function MysteryBoxRwdListView:onOkBtnClick()
    self:closeSelf()
end

return MysteryBoxRwdListView