-- 魔法觉醒
local MagicManager = require("game.magic.MagicManager")

MagicSkillUpAwakenPopView = class("MagicSkillUpAwakenPopView", function()
    return PopupBaseView:create()
end)
MagicSkillUpAwakenPopView.__index = MagicSkillUpAwakenPopView

local MagicSkillIconBgTag = {
    [1] = "skillIconBg_lv.png", --lv
    [2] = "skillIconBg_lan.png", --lan
    [3] = "skillIconBg_zi.png", --zi
    [4] = "skillIconBg_cheng.png", --cheng
    [5] = "skillIconBg_huang.png", --huang
}

local starPosXDelta = 50
local plistPath = ""
------------------------------------------ MagicSkillUpAwakenPopView：主界面 Start --------------------------------------------
function MagicSkillUpAwakenPopView:create(skillId)
    local view = MagicSkillUpAwakenPopView.new()
    Drequire("game.magic.skill.MagicSkillUpAwakenPopView_ui"):create(view, 0)
    if view:initView(skillId) == false then
        return nil
    end
    return view
end

function MagicSkillUpAwakenPopView:initView(skillId)
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.m_skillId = skillId

    --name
    local nametxt = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "name")
    self.ui.txt_name1:setString(getLang(nametxt))
    self.ui.txt_name2:setString(getLang(nametxt))

    --icon
    local iconTxt = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "icon") .. ".png"
    local frame = CCLoadSprite:call("getSF", iconTxt)
    if frame then
        self.ui.m_iconSprite1:setSpriteFrame(frame)
        self.ui.m_iconSprite2:setSpriteFrame(frame)
    end
    
    self.ui.m_titleLabel:setString(getLang("683165"))

    --content
    self.m_info = MagicManager.m_skillTbl[self.m_skillId]

    --技能背景读取动态资源
    self.m_iconColor = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "color")
    local iconPicName = MagicSkillIconBgTag[tonumber(self.m_iconColor)]
    local frame = CCLoadSprite:call("getSF", iconPicName)
    if frame then
        self.ui.img_skillIconBg1:setSpriteFrame(frame)
        self.ui.img_skillIconBg2:setSpriteFrame(frame)
    end

    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    plistPath = rootPath.."skinparticle/"
    self:refreshSkillView()
    return true
end

-- 刷新界面
function MagicSkillUpAwakenPopView:refreshSkillView(dict)
    self.ui.m_nowButton:setEnabled(true)
    self.m_info = MagicManager.m_skillTbl[self.m_skillId]
    -- dump(self.m_info, "MagicSkillActivePopView:initView(tbl)")

    --button
    self:setButtonStr()
    local goodsId, needNum = MagicManager.getAwakenNeedItem(self.m_skillId, self.m_info.awaken + 1)
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(goodsId))
    if tinfo ~= nil then
        local count = tinfo:call("getCNT")
        if count < needNum then
            --碎片不够 按钮不可用
            self.ui.m_nowButton:setEnabled(false)
        end
        self.ui.txt_needNum:setString(count .. "/" .. needNum)
        CCCommonUtilsForLua:call("createGoodsIcon", tonumber(goodsId), self.ui.node_needImg, CCSizeMake(40, 40))
    end

    --显示最大等级、星级
    if MagicManager.m_magic_skill and MagicManager.m_magic_skill.k15 then
        local maxTbl = string.split(MagicManager.m_magic_skill.k15, ";")
        if maxTbl and #maxTbl == 2 then
            if self.m_info.awaken == 0 then
                local maxTblK10 = string.split(MagicManager.m_magic_skill.k10, "|")
                self.ui.txt_contentTitle1:setString(getLang("683166", maxTblK10[1]))
            elseif self.m_info.awaken == 1 then
                self.ui.txt_contentTitle1:setString(getLang("683166", maxTbl[1]))
            end

            if dict then
                local dictTbl = dictToLuaTable(dict)
                if atoi(dictTbl.hasAwaken) == 1 then
                    self.ui.m_nodeAwakenTips:setVisible(true)
                    self.ui.m_nodeAwakenTips:setVisible(true)
                    self.ui.m_nowButton:setVisible(false)
                    self.ui.m_informationNode:setVisible(false)
                    self.ui.txt_contentTitle1:setPositionY(-20)
                end
            end
            
            if (self.m_info.awaken == 1 
                 and tonumber(self.m_info.level) < tonumber(maxTbl[1]))
            or (self.m_info.awaken == 2 
                 and tonumber(self.m_info.level) < tonumber(maxTbl[2])) then
                --已达到最大觉醒 按钮不可用
                self:setButtonStr()
                self.ui.txt_needNum:setString("(max)")
                self.ui.m_nowButton:setEnabled(false)
                self.ui.node_left:setPositionX(0)
                self.ui.node_right:setVisible(false)
                self.ui.img_arrow:setVisible(false)
    
                local awaken = MagicManager.m_skillTbl[self.m_skillId].awaken
                MagicManager.setAwakeLv(self.ui.m_leftAwakeNode, self.ui.m_leftAwakeBgSpr, self.ui.m_leftAwakeLvSpr, awaken, 0.8, true)
                return
            end
        end
    end

    --level
    self.ui.txt_level1:setString(self.m_info.level)
    self.ui.txt_level2:setString(tonumber(self.m_info.level))
    
    --star
    for i=1,5 do
        if tonumber(self.m_info.star) >= i then
            self.ui.node_star:getChildByTag(i):setVisible(true)
        else
            self.ui.node_star:getChildByTag(i):setVisible(false)
        end

        if tonumber(self.m_info.star) >= i then
            self.ui.node_star2:getChildByTag(i):setVisible(true)
        else
            self.ui.node_star2:getChildByTag(i):setVisible(false)
        end
    end

    local awaken = MagicManager.m_skillTbl[self.m_skillId].awaken
    MagicManager.setAwakeLv(self.ui.m_leftAwakeNode, self.ui.m_leftAwakeBgSpr, self.ui.m_leftAwakeLvSpr, awaken, 0.8, true)
    MagicManager.setAwakeLv(self.ui.m_rightAwakeNode, self.ui.m_rightAwakeBgSpr, self.ui.m_rightAwakeLvSpr, awaken + 1, 0.8, true)
end

function MagicSkillUpAwakenPopView:onCloseButtonClick( )
    self:getMagicPush(2)
    self:closeSelf()
end

function MagicSkillUpAwakenPopView:onClickInformation(  )
    MagicManager.getStaffMethodById(self.m_iconColor, self.m_skillId)
    self:closeSelf()
end

function MagicSkillUpAwakenPopView:onAwakenClick(  )
    MagicManager.upAwakenSkill(self.m_skillId)
end

function MagicSkillUpAwakenPopView:onEnter()
    UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.refreshSkillView, "magic.skill.refresh")
end

function MagicSkillUpAwakenPopView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "magic.skill.refresh")
end

function MagicSkillUpAwakenPopView:setButtonStr()
    local str = ""
    if self.m_info.awaken == 0 then
        str = getLang("683163")
    elseif self.m_info.awaken == 1 then
        str = getLang("683164")
    else
        str = getLang("683162")
    end
    self.ui.txt_buttonContent:setString(str)
end

function MagicSkillUpAwakenPopView:onHasAwakenClick()
    self:getMagicPush(1)
    self:closeSelf()
end

function MagicSkillUpAwakenPopView:getMagicPush(type)
    if CCCommonUtilsForLua:isFunOpenByKey("magic_push") 
    and MagicManager.canPushMagic(self.m_skillId) then
        local itemList = LiBaoController.getInstance():getExchangeListByShowType("310")
        if not table.isNilOrEmpty(itemList) then
            if type == 1 then
                LogController:postEventLog("MagicLibaoPushConfirm", {TIME=getWorldTime()})
            else
                LogController:postEventLog("MagicLibaoPushClose", {TIME=getWorldTime()})
            end
            local view = myRequire("game.LiBao.LibaoCommonPopupView"):create(itemList)
            view:setCloseCallBackTag(true)
            PopupViewController:call("addPopupView", view)
        end
    end

end

return MagicSkillUpAwakenPopView