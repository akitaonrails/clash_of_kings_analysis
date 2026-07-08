----------------------------
-- Author: Elex
-- Date: 2019-03-06 Wednesday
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
local MagicWearView_ui = class("MagicWearView_ui")

--#ui propertys


--#function
function MagicWearView_ui:create(owner, viewType, paramTable)
	local ret = MagicWearView_ui.new()
	CustomUtility:LoadUi("MagicWearView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MagicWearView_ui:initLang()
	LabelSmoker:setText(self.m_informationTxt, "102104")
end

function MagicWearView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicWearView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicWearView_ui:onInfoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoButtonClick", pSender, event)
end

function MagicWearView_ui:onTipsButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipsButtonClick", pSender, event)
end

function MagicWearView_ui:onUnlockBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUnlockBtnClick", pSender, event)
end

function MagicWearView_ui:onClickInformation(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInformation", pSender, event)
end

function MagicWearView_ui:initTableView()
	TableViewSmoker:createView(self, "tbl_tab", "game.magic.wear.MagicWearTitleCell", 0, 5, "MagicWearTitleCell")
	TableViewSmoker:createView(self, "tbl_icon", "game.magic.wear.MagicWearIconCell", 0, 4, "MagicWearIconCell")
	TableViewSmoker:createView(self, "tbl_skill", "game.magic.wear.MagicWearCell", 1, 4, "MagicWearCell")
end

function MagicWearView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MagicWearView_ui

