----------------------------
-- Author: Elex
-- Date: 2022-09-29 Thursday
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
local FactionKingdomTechRecommentView_ui = class("FactionKingdomTechRecommentView_ui")

--#ui propertys


--#function
function FactionKingdomTechRecommentView_ui:create(owner, viewType, paramTable)
	local ret = FactionKingdomTechRecommentView_ui.new()
	CustomUtility:LoadUi("FactionKingdomTechRecommentView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FactionKingdomTechRecommentView_ui:initLang()
end

function FactionKingdomTechRecommentView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionKingdomTechRecommentView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionKingdomTechRecommentView_ui:onRecBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRecBtnClick", pSender, event)
end

function FactionKingdomTechRecommentView_ui:initTableView()
	TableViewSmoker:createView(self, "m_List", "game.NewWorld.tech.FactionKingdomTechRecommentCell", 1, 10, "FactionKingdomTechRecommentCell")
end

function FactionKingdomTechRecommentView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FactionKingdomTechRecommentView_ui

