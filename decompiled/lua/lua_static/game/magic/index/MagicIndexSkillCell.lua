local MagicIndexSkillCell = class("MagicIndexSkillCell", function()
    return cc.Layer:create()
end)

local MagicSkillIconBgTag = {
    [1] = "skillIconBg_lv.png", --lv
    [2] = "skillIconBg_lan.png", --lan
    [3] = "skillIconBg_zi.png", --zi
    [4] = "skillIconBg_cheng.png", --cheng
    [5] = "skillIconBg_huang.png", --huang
}

local MagicSkillIconGrayBgTag = {
    [1] = "skillIconBg_lv_1.png", --lv
    [2] = "skillIconBg_lan_1.png", --lan
    [3] = "skillIconBg_zi_1.png", --zi
    [4] = "skillIconBg_cheng_1.png", --cheng
    [5] = "skillIconBg_huang_1.png", --huang
}

function MagicIndexSkillCell:create(idx)
    local ret = MagicIndexSkillCell.new()
    Drequire("game.magic.index.MagicIndexSkillCell_ui"):create(ret)
    return ret
end

function MagicIndexSkillCell:refreshCell(info , idx)
	-- dump(info,"MagicIndexSkillCell:refreshCell")
	self.m_skillId = info.skillId
	self.m_allCount = info.allCount
	--根据总cell数量调整位置
	self.ui.node_left:setPositionX(300/self.m_allCount)
	--name
    local nametxt = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "name")
    self.ui.m_objName:setString(getLang(nametxt))

    --star
    local starTxt = tonumber(MagicManager.m_skillTbl[self.m_skillId].star)
    local isActived = MagicManager.m_skillTbl[self.m_skillId].isActived
    if isActived then
    	self.ui.node_star:setVisible(true)
	    for i=1,5 do
	        if starTxt >= i then
	            self.ui.node_star:getChildByTag(i):setVisible(true)
	        else
	            self.ui.node_star:getChildByTag(i):setVisible(false)
	        end
	    end
	else
		self.ui.node_star:setVisible(false)
	end
    --icon
    local iconTxt = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "icon") .. ".png"
    local frame = CCLoadSprite:call("getSF", iconTxt)
    if frame then
        self.ui.m_iconSprite:setSpriteFrame(frame)
    end
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_iconSprite, not isActived)

    --技能背景读取动态资源
    local iconColor = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "color")
    local iconPicName = MagicSkillIconBgTag[tonumber(iconColor)]
    if not MagicManager.m_skillTbl[self.m_skillId].isActived then
        iconPicName = MagicSkillIconGrayBgTag[tonumber(iconColor)]
    end
    local frame = CCLoadSprite:call("getSF", iconPicName)
    if frame then
        self.ui.img_skillIconBg:setSpriteFrame(frame)
    end

    local awaken = MagicManager.m_skillTbl[self.m_skillId].awaken
    MagicManager.setAwakeLv(self.ui.m_awakeNode, self.ui.m_awakeBgSpr, self.ui.m_awakeLvSpr, awaken, 0.6, false)
end

function MagicIndexSkillCell:onEnter(  )
end

function MagicIndexSkillCell:onExit( )
end

-- 点击图标
function MagicIndexSkillCell:onBtnClick()
    Dprint('MagicIndexSkillCell:onBtnClick',self.m_skillId)
    local view = Drequire("game.magic.skill.MagicSkillView"):create(self.m_skillId)
    PopupViewController:addPopupInView(view)
end


return MagicIndexSkillCell
