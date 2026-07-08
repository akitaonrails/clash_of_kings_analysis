----------------------------
-- Author: Elex
-- Date: 2022-03-03 Thursday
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
local BlindBoxRankCell_ui = class("BlindBoxRankCell_ui")

--#ui propertys


--#function
function BlindBoxRankCell_ui:create(owner, viewType, paramTable)
	local ret = BlindBoxRankCell_ui.new()
	CustomUtility:LoadUi("BlindBoxRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BlindBoxRankCell_ui:initLang()
	ButtonSmoker:setText(self.m_nodeAtlas, "101135")
end

function BlindBoxRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BlindBoxRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BlindBoxRankCell_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

function BlindBoxRankCell_ui:onClickAtlas(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAtlas", pSender, event)
end

return BlindBoxRankCell_ui

