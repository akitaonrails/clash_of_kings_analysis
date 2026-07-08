----------------------------
-- Author: Elex
-- Date: 2026-01-22 Thursday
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
local AbyssWarRankSubView_ui = class("AbyssWarRankSubView_ui")

--#ui propertys


--#function
function AbyssWarRankSubView_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarRankSubView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AbyssWarRankSubView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarRankSubView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "108100")
	LabelSmoker:setText(self.m_lbTitleName, "171031")
	LabelSmoker:setText(self.m_lbTitleScore, "4511035")
	LabelSmoker:setText(self.m_lbListTip, "170042")
	LabelSmoker:setText(self.m_pLabelTTF2, "53119872")
end

function AbyssWarRankSubView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarRankSubView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AbyssWarRankSubView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function AbyssWarRankSubView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function AbyssWarRankSubView_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

function AbyssWarRankSubView_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

function AbyssWarRankSubView_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

function AbyssWarRankSubView_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

function AbyssWarRankSubView_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

function AbyssWarRankSubView_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

function AbyssWarRankSubView_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

return AbyssWarRankSubView_ui

