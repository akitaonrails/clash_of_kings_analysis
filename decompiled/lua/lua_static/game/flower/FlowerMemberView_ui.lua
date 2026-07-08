----------------------------
-- Author: Elex
-- Date: 2020-02-09 Sunday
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
local FlowerMemberView_ui = class("FlowerMemberView_ui")

--#ui propertys


--#function
function FlowerMemberView_ui:create(owner, viewType, paramTable)
	local ret = FlowerMemberView_ui.new()
	CustomUtility:LoadUi("FlowerMemberView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FlowerMemberView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "42600001")
	LabelSmoker:setText(self.m_text1, "42600025")
	LabelSmoker:setText(self.m_pLabelTTF47, "108101")
	LabelSmoker:setText(self.m_pLabelTTF48, "42600022")
end

function FlowerMemberView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FlowerMemberView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FlowerMemberView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function FlowerMemberView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.flower.FlowerMemberCell", 1, 6, "FlowerMemberCell")
end

function FlowerMemberView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FlowerMemberView_ui

