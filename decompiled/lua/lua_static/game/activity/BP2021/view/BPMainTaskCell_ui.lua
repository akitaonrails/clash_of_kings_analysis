----------------------------
-- Author: Elex
-- Date: 2021-12-22 Wednesday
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
local BPMainTaskCell_ui = class("BPMainTaskCell_ui")

--#ui propertys


--#function
function BPMainTaskCell_ui:create(owner, viewType, paramTable)
	local ret = BPMainTaskCell_ui.new()
	CustomUtility:LoadUi("BPMainTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BPMainTaskCell_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel2, "160022")
	LabelSmoker:setText(self.m_lblGet1, "164234")
	LabelSmoker:setText(self.m_lblGet2, "164234")
	LabelSmoker:setText(self.m_lblGet3, "164234")
end

function BPMainTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BPMainTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BPMainTaskCell_ui:onClickBtnGet1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet1", pSender, event)
end

function BPMainTaskCell_ui:onClickBtnGet2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet2", pSender, event)
end

function BPMainTaskCell_ui:onClickBtnGet3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet3", pSender, event)
end

function BPMainTaskCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView1", "game.activity.BP2021.view.BPMainRewardCell", 0, 10, "BPMainRewardCell")
	TableViewSmoker:createView(self, "m_listTableView2", "game.activity.BP2021.view.BPMainRewardCell", 0, 10, "BPMainRewardCell")
	TableViewSmoker:createView(self, "m_listTableView3", "game.activity.BP2021.view.BPMainRewardCell", 0, 10, "BPMainRewardCell")
end

function BPMainTaskCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BPMainTaskCell_ui

