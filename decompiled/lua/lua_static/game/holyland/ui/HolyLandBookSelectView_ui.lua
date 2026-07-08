----------------------------
-- Author: Elex
-- Date: 2025-05-14 Wednesday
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
local HolyLandBookSelectView_ui = class("HolyLandBookSelectView_ui")

--#ui propertys


--#function
function HolyLandBookSelectView_ui:create(owner, viewType, paramTable)
	local ret = HolyLandBookSelectView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandBookSelectView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HolyLandBookSelectView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
	LabelSmoker:setText(self.m_propName, "9700204")
	LabelSmoker:setText(self.m_propValue, "9700204")
	LabelSmoker:setText(self.m_title2, "9700204")
	ButtonSmoker:setText(self.m_pageBtn1, "361018")
	ButtonSmoker:setText(self.m_pageBtn2, "361019")
end

function HolyLandBookSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandBookSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandBookSelectView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function HolyLandBookSelectView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function HolyLandBookSelectView_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function HolyLandBookSelectView_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function HolyLandBookSelectView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbAttr", "game.holyland.ui.HolylandBattleBookAttrCell", 1, 6, "HolylandBookAttrCell")
	TableViewSmoker:createView(self, "m_tbBook", "game.holyland.ui.HolylandBookSelectCell", 1, 3, "HolylandBookSelectCell")
	TableViewSmoker:createView(self, "m_selectTbl", "game.holyland.ui.HolylandFTBattleSelectCell", 1, 1, "HolylandFTBattleSelectCell")
end

function HolyLandBookSelectView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HolyLandBookSelectView_ui

