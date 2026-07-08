-- @Author:fenghaibin 
-- @Date: 2020-07-15
-- @Description: 神秘宝箱获取物品展示页面
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local MysteryBoxChestView = class("MysteryBoxChestView", PopupBaseView)

function MysteryBoxChestView:create(showData, rwdData)
    local view = MysteryBoxChestView.new()
    -- utils.getExtendClass( "Template_ui" ):create(view,"MysteryBoxChestView.ccbi",0,nil,true,{})
    utils.getExtendClass( "Template_ui" ):create(view,"MysteryBoxChestView.ccbi",0,viewSize,true,nil)
    if view:initView(showData, rwdData) then
        return view
    end
end

function MysteryBoxChestView:initView(showData, rwdData)
    self.showData = showData
    self.rwdData = rwdData
    self.ui.m_titleLabel:setString(getLang("107502"))
	self:initTableView()
    self:refreshView(showData)
    self:registerTouchFuncs()
	return true
end

function MysteryBoxChestView:onEnter()
    -- body
end

function MysteryBoxChestView:onExit()
    if not table.isNilOrEmpty(self.rwdData) then
        local rwdArr = luaToArray(self.rwdData)
        local rwdInfo = RewardController:call("retReward", rwdArr)  --同步数据
        CCSafeNotificationCenter:postNotification(MSG_REFREASH_TOOL_DATA)
    end
end

function MysteryBoxChestView:refreshView(data)
    self:setTableViewDataSource("m_tableNode", data)
end

function MysteryBoxChestView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_tableNode", 
		"game.MysteryBox.MysteryBoxChestCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
		5, "MysteryBoxChestCell")
end

function MysteryBoxChestView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function MysteryBoxChestView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBG, x, y) then
        self.touchType = 1
    end
    return true
end

function MysteryBoxChestView:onTouchMoved(x, y)

end

function MysteryBoxChestView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBG, x, y)==false then
        PopupViewController:call("removeLastPopupView")
    end
end

return MysteryBoxChestView