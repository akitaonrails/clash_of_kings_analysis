----------------------------
-- Author: Elex
-- Date: 2025-11-14 Friday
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
local ChangeServer2025RankView_ui = class("ChangeServer2025RankView_ui")

--#ui propertys


--#function
function ChangeServer2025RankView_ui:create(owner, viewType, paramTable)
	local ret = ChangeServer2025RankView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ChangeServer2025RankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChangeServer2025RankView_ui:initLang()
	LabelSmoker:setText(self.m_lbInfoDes, "383010")
	LabelSmoker:setText(self.m_labelTitle, "108100")
	LabelSmoker:setText(self.m_lbListTip, "170042")
end

function ChangeServer2025RankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChangeServer2025RankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChangeServer2025RankView_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

function ChangeServer2025RankView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function ChangeServer2025RankView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

return ChangeServer2025RankView_ui

