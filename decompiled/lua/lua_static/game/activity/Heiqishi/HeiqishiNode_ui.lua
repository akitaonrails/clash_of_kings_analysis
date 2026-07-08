----------------------------
-- Author: Elex
-- Date: 2025-02-07 Friday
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
local HeiqishiNode_ui = class("HeiqishiNode_ui")

--#ui propertys


--#function
function HeiqishiNode_ui:create(owner, viewType, paramTable)
	local ret = HeiqishiNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HeiqishiNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HeiqishiNode_ui:initLang()
	LabelSmoker:setText(self.m_lb3, "150215")
	LabelSmoker:setText(self.m_lb4, "52666501")
	LabelSmoker:setText(self.m_lb5, "52666502")
	LabelSmoker:setText(self.m_lb7, "9461026")
	LabelSmoker:setText(self.m_lb8, "9711837")
	LabelSmoker:setText(self.m_lb9, "103702")
	LabelSmoker:setText(self.m_lb10, "164138")
	ButtonSmoker:setText(self.m_btn, "103059")
end

function HeiqishiNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeiqishiNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeiqishiNode_ui:onClickBtnSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelect", pSender, event)
end

function HeiqishiNode_ui:onClickBlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBlock", pSender, event)
end

function HeiqishiNode_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function HeiqishiNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_TBReward", "game.activity.Heiqishi.HeiqishiCell", 1, 8, "HeiqishiCell")
	TableViewSmoker:createView(self, "m_tableViewBtn", "game.activity.Heiqishi.HeiqishiBtnCell", 1, 10, "HeiqishiBtnCell")
end

function HeiqishiNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeiqishiNode_ui

