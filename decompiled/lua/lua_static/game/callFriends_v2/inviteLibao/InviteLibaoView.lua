-- @Author:fenghaibin 
-- @Date: 2020-06-30
-- @Description: 新召回礼包主页面
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local InviteLibaoView = class("InviteLibaoView",cc.Layer)
local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
function InviteLibaoView:create(viewSize)
    local view = InviteLibaoView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"InviteLibaoView.ccbi",0,viewSize,true,{})
	view.ctl = require("game.callFriends_v2.inviteLibao.InviteLibaoController"):getInstance()
    if view:initView() then
        return view
    end
end

function InviteLibaoView:initView()
	CCLoadSprite:call("loadDynamicResourceByName", "libao_face")
    CCLoadSprite:call("loadDynamicResourceByName", "LibaoGaiBanV1_face")
	self:initTableView()
	self:refreshView()
	return true
end

function InviteLibaoView:refreshView()
	self.ui.m_allBuyLabel:setVisible(false)
	local allLibaoList = self.ctl:getAllInviteLibaoList()
	if table.isNilOrEmpty(allLibaoList) then
		self.ui.m_allBuyLabel:setString(getLang("45005674"))	--45005674=当前礼包已全部购买完毕
		self.ui.m_allBuyLabel:setVisible(true)
		self.ui.m_contentTable:setVisible(false)
	else
		local mergeLibaoList =  ModifyLibaoMgrInst:_mergeGroupData(allLibaoList)
		LiBaoController.getInstance():removeTimeoutNewPopupValue()
		table.sort(mergeLibaoList, function(a, b) 
			local newPopupA = LiBaoController.getInstance():getNewPopupValue(a)
			local newPopupB = LiBaoController.getInstance():getNewPopupValue(b)
			if newPopupA == newPopupB then
				return tonumber(a.id) > tonumber(b.id)
			end
			return newPopupA > newPopupB
		end)
		self:setTableViewDataSource("m_contentTable", mergeLibaoList)
	end
end

function InviteLibaoView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.callFriends_v2.inviteLibao.InviteLibaoCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
		2, "InviteLibaoCell")
end

function InviteLibaoView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function InviteLibaoView:onEnter()
	registerScriptObserver(self, self.refreshView, GOLDEXCHANGE_LIST_CHANGE)
end

function InviteLibaoView:onExit()
	unregisterScriptObserver(self, GOLDEXCHANGE_LIST_CHANGE)
end

return InviteLibaoView