----------------------------
-- Author: Elex
-- Date: 2020-12-31 Thursday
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
local TenKingdomsRankCell_ui = class("TenKingdomsRankCell_ui")

--#ui propertys


--#function
function TenKingdomsRankCell_ui:create(owner, viewType, paramTable)
	local ret = TenKingdomsRankCell_ui.new()
	CustomUtility:LoadUi("TenKingdomsRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TenKingdomsRankCell_ui:initLang()
end

function TenKingdomsRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TenKingdomsRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TenKingdomsRankCell_ui:onClickSearchBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearchBtn", pSender, event)
end

function TenKingdomsRankCell_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

function TenKingdomsRankCell_ui:onMoreButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMoreButtonClick", pSender, event)
end

return TenKingdomsRankCell_ui

