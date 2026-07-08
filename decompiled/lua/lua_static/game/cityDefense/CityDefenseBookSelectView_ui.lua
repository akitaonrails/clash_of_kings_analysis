----------------------------
-- Author: Elex
-- Date: 2023-06-28 Wednesday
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
local CityDefenseBookSelectView_ui = class("CityDefenseBookSelectView_ui")

--#ui propertys


--#function
function CityDefenseBookSelectView_ui:create(owner, viewType, paramTable)
	local ret = CityDefenseBookSelectView_ui.new()
	CustomUtility:LoadUi("CityDefenseBookSelectView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CityDefenseBookSelectView_ui:initLang()
	LabelSmoker:setText(self.m_propName, "9700204")
	LabelSmoker:setText(self.m_propValue, "119056")
	LabelSmoker:setText(self.m_titleLabel, "52145711")
	ButtonSmoker:setText(self.m_confirmBtn, "9461731")
	ButtonSmoker:setText(self.m_pageBtn1, "361018")
	ButtonSmoker:setText(self.m_pageBtn2, "361019")
	ButtonSmoker:setText(self.m_cancelBtn, "52585053")
end

function CityDefenseBookSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CityDefenseBookSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CityDefenseBookSelectView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function CityDefenseBookSelectView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function CityDefenseBookSelectView_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function CityDefenseBookSelectView_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function CityDefenseBookSelectView_ui:onClickCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel", pSender, event)
end

function CityDefenseBookSelectView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbAttr", "game.BattleBook.BattleBookAttrCell", 1, 6, "BattleBookAttrCell")
	TableViewSmoker:createView(self, "m_tbBook", "game.cityDefense.CityDefenseBookSelectCell", 1, 3, "CityDefenseBookSelectCell")
	TableViewSmoker:createView(self, "m_selectTbl", "game.cityDefense.CityDefenseFTBattleSelectCell", 1, 3, "CityDefenseFTBattleSelectCell")
end

function CityDefenseBookSelectView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CityDefenseBookSelectView_ui

