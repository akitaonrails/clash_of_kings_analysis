----------------------------
-- Author: Elex
-- Date: 2025-04-02 Wednesday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local WishTreeView_ui = class("WishTreeView_ui")

--#ui propertys


--#function
function WishTreeView_ui:create(owner, viewType, paramTable)
	local ret = WishTreeView_ui.new()
	CustomUtility:LoadUi("WishTreeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function WishTreeView_ui:initLang()
	LabelSmoker:setText(self.m_lbTodayItem, "380202")
	LabelSmoker:setText(self.m_lbFree, "380201")
	LabelSmoker:setText(self.m_labelTitle, "176815")
	MarqueeSmoker:setText(self.m_lb1, "380204")
end

function WishTreeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WishTreeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WishTreeView_ui:onClickRewardBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRewardBtn", pSender, event)
end

function WishTreeView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function WishTreeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbTask", "game.WishTree.WishTreeTaskCell", 1, 4, "WishTreeTaskCell")
end

function WishTreeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return WishTreeView_ui

