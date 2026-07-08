----------------------------
-- Author: Elex
-- Date: 2022-09-27 Tuesday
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
local BattleBookAllAttrView_ui = class("BattleBookAllAttrView_ui")

--#ui propertys


--#function
function BattleBookAllAttrView_ui:create(owner, viewType, paramTable)
	local ret = BattleBookAllAttrView_ui.new()
	CustomUtility:LoadUi("BattleBookAllAttrView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BattleBookAllAttrView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9712324")
	LabelSmoker:setText(self.m_lbTitle, "361026")
	LabelSmoker:setText(self.m_title1, "361016")
	LabelSmoker:setText(self.m_title3, "361017")
	LabelSmoker:setText(self.m_lb1, "362016")
end

function BattleBookAllAttrView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattleBookAllAttrView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattleBookAllAttrView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function BattleBookAllAttrView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbAttr", "game.BattleBook.BattleBookAttrCell", 1, 10, "BattleBookAttrCell")
end

function BattleBookAllAttrView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BattleBookAllAttrView_ui

