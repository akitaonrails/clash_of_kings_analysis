----------------------------
-- Author: Elex
-- Date: 2018-12-20 Thursday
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
local MaxPropertyRankCell_ui = class("MaxPropertyRankCell_ui")

--#ui propertys


--#function
function MaxPropertyRankCell_ui:create(owner, viewType, paramTable)
	local ret = MaxPropertyRankCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("MaxPropertyRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MaxPropertyRankCell_ui:initLang()
end

function MaxPropertyRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MaxPropertyRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MaxPropertyRankCell_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

function MaxPropertyRankCell_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

return MaxPropertyRankCell_ui

