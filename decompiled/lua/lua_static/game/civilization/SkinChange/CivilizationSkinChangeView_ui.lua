----------------------------
-- Author: Elex
-- Date: 2020-05-21 Thursday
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
local CivilizationSkinChangeView_ui = class("CivilizationSkinChangeView_ui")

--#ui propertys


--#function
function CivilizationSkinChangeView_ui:create(owner, viewType, paramTable)
	local ret = CivilizationSkinChangeView_ui.new()
	CustomUtility:LoadUi("CivilizationSkinChangeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CivilizationSkinChangeView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "624829")
	LabelSmoker:setText(self.m_lblDes, "624830")
end

function CivilizationSkinChangeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationSkinChangeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationSkinChangeView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function CivilizationSkinChangeView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function CivilizationSkinChangeView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function CivilizationSkinChangeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.civilization.SkinChange.CivilizationSkinChangeCell", 1, 5, "CivilizationSkinChangeCell")
end

function CivilizationSkinChangeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CivilizationSkinChangeView_ui

