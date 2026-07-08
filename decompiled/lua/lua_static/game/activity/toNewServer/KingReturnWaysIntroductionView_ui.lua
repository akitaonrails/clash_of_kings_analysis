----------------------------
-- Author: Elex
-- Date: 2020-09-02 Wednesday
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
local KingReturnWaysIntroductionView_ui = class("KingReturnWaysIntroductionView_ui")

--#ui propertys


--#function
function KingReturnWaysIntroductionView_ui:create(owner, viewType, paramTable)
	local ret = KingReturnWaysIntroductionView_ui.new()
	CustomUtility:LoadUi("KingReturnWaysIntroductionView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingReturnWaysIntroductionView_ui:initLang()
end

function KingReturnWaysIntroductionView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnWaysIntroductionView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnWaysIntroductionView_ui:onClickLeftBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeftBtn", pSender, event)
end

function KingReturnWaysIntroductionView_ui:onClickRightBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRightBtn", pSender, event)
end

return KingReturnWaysIntroductionView_ui

