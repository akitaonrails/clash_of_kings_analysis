----------------------------
-- Author: Elex
-- Date: 2026-05-28 Thursday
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
local NCPetConTractCallView_ui = class("NCPetConTractCallView_ui")

--#ui propertys


--#function
function NCPetConTractCallView_ui:create(owner, viewType, paramTable)
	local ret = NCPetConTractCallView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NCPetConTractCallView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NCPetConTractCallView_ui:initLang()
	LabelSmoker:setText(self.m_lbTip, "52237393")
	LabelSmoker:setText(self.m_pLabelTTF129, "52237298")
	ButtonSmoker:setText(self.m_btnCall, "52237136")
	ButtonSmoker:setText(self.m_btnCallTen, "52237137")
end

function NCPetConTractCallView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetConTractCallView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetConTractCallView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function NCPetConTractCallView_ui:onClickBtnSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelect", pSender, event)
end

function NCPetConTractCallView_ui:onClickBtnSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelect", pSender, event)
end

function NCPetConTractCallView_ui:onClickBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnReward", pSender, event)
end

function NCPetConTractCallView_ui:onClickBtnCall(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCall", pSender, event)
end

function NCPetConTractCallView_ui:onClickBtnCallTen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCallTen", pSender, event)
end

function NCPetConTractCallView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbReward", "game.NightCity.nightPet.NCPetConTractCall.NCPetConTractRewardCell", 1, 4, "NCPetConTractRewardCell")
end

function NCPetConTractCallView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NCPetConTractCallView_ui

