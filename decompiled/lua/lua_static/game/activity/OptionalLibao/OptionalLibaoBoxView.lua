-- @Author:fenghaibin 
-- @Date: 2020-12-17
-- @Description: 自选礼包活动 选择页面

local OptionalLibaoBoxView = class("OptionalLibaoBoxView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function OptionalLibaoBoxView:ctor(viewSize, params, callback)
    utils.getExtendClass( "Template_ui" ):create(self,"OptionalLibaoBoxView.ccbi",0,viewSize,true,
    {"onClickBtnFaq", "onClickBtnClose", "onComfrimBtn"})
	self:initView(params, callback)
end

function OptionalLibaoBoxView:initView(params, callback)
    self:call("setModelLayerOpacity", 0)
    self:registerTouchFuncs()
    self.m_selectEvent = utils.getEventClass():new()
    self.m_selectEvent:add(self.refreshSelect,self)
    self:initTableView()
    self.m_data = params
    self.m_callback = callback
    self.selectIdx = -1
    if params.selIdx then
        self.selectIdx = params.selIdx - 1
    end
    local cellListData = params.chooseData
    local function callback(idx)
        return self.selectIdx == tonumber(idx)
    end
    for k,v in ipairs(cellListData) do
        v.selectEvent = self.m_selectEvent
        v.selectCb = callback
    end
    self:setTableViewDataSource("m_contentTable", cellListData)
    return true
end

function OptionalLibaoBoxView:refreshSelect(tbl)
    self.selectIdx = tonumber(tbl.index)
    if self.m_callback then
        self.m_callback(self.selectIdx)
    end
    self:closeSelf()
end

function OptionalLibaoBoxView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.OptionalLibao.OptionalLibaoMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function OptionalLibaoBoxView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.OptionalLibao.OptionalLibaoBoxCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        6, "OptionalLibaoBoxCell")
end

function OptionalLibaoBoxView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function OptionalLibaoBoxView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function OptionalLibaoBoxView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchBg, x, y) then
        self.touchType = 1
    end
    return true
end

function OptionalLibaoBoxView:onTouchMoved(x, y)
end

function OptionalLibaoBoxView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchBg, x, y)==false then
        self:closeSelf()
    end
end

return OptionalLibaoBoxView