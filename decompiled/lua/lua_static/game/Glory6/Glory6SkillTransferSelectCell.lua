
local Glory6Manager = require("game.Glory6.Glory6Manager")
local Glory6SkillTransferSelectCell = class("Glory6SkillTransferSelectCell",
	function ()
		return cc.Layer:create()
	end)

Glory6SkillTransferSelectCell.__index = Glory6SkillTransferSelectCell


function Glory6SkillTransferSelectCell:create(param)
	local cell = Glory6SkillTransferSelectCell.new()
	Drequire("game.Glory6.Glory6SkillTransferSelectCell_ui"):create(cell)
	if cell:initView(param) then
		return cell
	end
end

function Glory6SkillTransferSelectCell:initView(param)
	self.ui.m_btnLabel:setString(getLang("101731"))
	return true
end

function Glory6SkillTransferSelectCell:refreshCell(info,idx)
	-- dump(info,"hxq info is")
	self.m_skillId = info.origonSkillId
	self.m_armyId = info.armyId
	self.uuid = info.uuid
	self.transferSkillId = info.transferSkillId
	self.target_armyId = info.target_armyId
	self.level =info.level
	
	local armyName = CCCommonUtilsForLua:call("getPropById",self.m_armyId,"name")

	self.ui.m_armyName:setString(getLang(armyName))
	
	self.skillName = getLang(CCCommonUtilsForLua:call("getPropById",self.m_skillId,"name"))
	self.ui.m_skillinfo:setString("Lv"..self.level..self.skillName)

	self.ui.m_IconSpr:removeAllChildren()
	local m_nowSkillId = Glory6Manager.armyData[self.m_skillId].nowSkillId
	local skillPicName = CCCommonUtilsForLua:call("getPropById",tostring(m_nowSkillId),"icon")..".png"
    if skillPicName then
        self.ui.m_IconSpr:addChild(CCLoadSprite:createSprite(skillPicName))
        self.ui.m_IconSpr:setScale(1)
    end
end

function Glory6SkillTransferSelectCell:onClickYesBtn()
	local transferSkillUuid = Glory6Manager.armyData[self.transferSkillId].uuid

	local view = Drequire("game.Glory6.Glory6SkillTransferView"):create(self.m_skillId,self.transferSkillId,self.target_armyId)
	PopupViewController:call("addPopupView", view)
	CCSafeNotificationCenter:postNotification("Glory6_transferSkill_sure")
end

function Glory6SkillTransferSelectCell:onClickSelect()
	dump(self.m_skillId,"hxq self.m_skillId is")
	local function callback() self:onClickYesBtn() end
	local callfunc = cc.CallFunc:create(callback)
	--你确定要将{0}的LV.{1}级技能转化？\n转化一旦完成该技能将变为1级
	local armyName = getLang(CCCommonUtilsForLua:call("getPropById",self.m_armyId,"name"))
	local txt = getLang("101732",armyName, tostring(self.level))

	local dia = YesNoDialog:call("show", txt, callfunc)
	dia:call("showCancelButton")
	dia:call("setYesButtonTitle", getLang("confirm"))
	dia:call("setNoButtonTitle", getLang("cancel_btn_label"))
end

return Glory6SkillTransferSelectCell