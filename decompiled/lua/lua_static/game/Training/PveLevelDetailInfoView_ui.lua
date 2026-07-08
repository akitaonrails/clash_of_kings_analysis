----------------------------
-- Author: Elex
-- Date: 2021-02-25 Thursday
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
local PveLevelDetailInfoView_ui = class("PveLevelDetailInfoView_ui")

--#ui propertys


--#function
function PveLevelDetailInfoView_ui:create(owner, viewType, paramTable)
	local ret = PveLevelDetailInfoView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PveLevelDetailInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveLevelDetailInfoView_ui:initLang()
end

function PveLevelDetailInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveLevelDetailInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveLevelDetailInfoView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

return PveLevelDetailInfoView_ui

