local MagicManager = require("game.magic.MagicManager")

MagicSkillUpStarPopView = class("MagicSkillUpStarPopView", function()
    return PopupBaseView:create()
end)
MagicSkillUpStarPopView.__index = MagicSkillUpStarPopView

local MagicSkillIconBgTag = {
    [1] = "skillIconBg_lv.png", --lv
    [2] = "skillIconBg_lan.png", --lan
    [3] = "skillIconBg_zi.png", --zi
    [4] = "skillIconBg_cheng.png", --cheng
    [5] = "skillIconBg_huang.png", --huang
}

local starPosXDelta = 50
local plistPath = ""
------------------------------------------ MagicSkillUpStarPopView：主界面 Start --------------------------------------------
function MagicSkillUpStarPopView:create(skillId)
    local view = MagicSkillUpStarPopView.new()
    Drequire("game.magic.skill.MagicSkillUpStarPopView_ui"):create(view, 0)
    if view:initView(skillId) == false then
        return nil
    end
    return view
end

function MagicSkillUpStarPopView:initView(skillId)
    Dprint("MagicSkillUpStarPopView:initView")
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.m_skillId = skillId
    self.m_isFirstIn = true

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
    
    self.ui.m_titleLabel:setString(getLang("176469"))

    --content
    self.ui.txt_contentTitle1:setString(getLang("146532"))
    self.ui.txt_contentTitle2:setString(getLang("176470"))
    -- local magic_star = CCCommonUtilsForLua:getGroupByKey("magic_star")
    self.m_starDesc = ""
    local starValue = ""
    -- value="1;1|2;2|3;3|4;4|5;5"
    --176460=被动技能：攻击玩家城堡时，我方行军速度提升{0}倍，所有士兵攻击速度提升{1}%，攻击伤害提升{2}%（需佩戴才可生效）
    self.m_starDescTbl = {}
    self.m_starValueTbl = {}
    self.m_info = MagicManager.m_skillTbl[self.m_skillId]

    -- for k,v in ipairs4ScatteredT(magic_star) do
    --     if tonumber(v.skill_id) == tonumber(self.m_skillId) then
    --         if atoi(v.star) == atoi(self.m_info.star) then
    --             -- self.m_starDesc = v.description
    --             self.m_skillType = v.skill_type
    --         end
    --         table.insert(self.m_starDescTbl, v.description)
    --         table.insert(self.m_starValueTbl, v.value)
    --     end
    -- end

    local configMap = MagicManager:getMagicStarCfgByID(self.m_skillId)
    if configMap then
        for _, v in ipairs(configMap) do
            if atoi(v.star) == atoi(self.m_info.star) then
                -- self.m_starDesc = v.description
                self.m_skillType = v.skill_type
            end
            table.insert(self.m_starDescTbl, v.description)
            table.insert(self.m_starValueTbl, v.value)
        end
    end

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
function MagicSkillUpStarPopView:refreshSkillView()
    self.ui.m_nowButton:setEnabled(true)
    self.m_info = MagicManager.m_skillTbl[self.m_skillId]
    dump(self.m_info, "MagicSkillActivePopView:initView(tbl)")

    --button
    self.ui.txt_buttonContent:setString(getLang("176469"))
    local goodsId = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "item_id")
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(goodsId))
    if tinfo == nil then
        return
    end

    --<ItemSpec id="185601" skill_id="186200" item="213894" num="1;10|2;10|3;20|4;30|5;50" status_id="12000196|12000197|12000198|12000199|12000200" description="176432" type="2|2" value="1;15;22|2;20;22|3;25;22|4;30;22|5;40;22" skill_type="1"/>
    local needNum = 0
    -- local magic_star = CCCommonUtilsForLua:getGroupByKey("magic_star")
    -- if magic_star then
    --     for k,v in ipairs4ScatteredT(magic_star) do
    --         if v.skill_id and tonumber(v.skill_id) == tonumber(self.m_skillId) and atoi(v.star) == atoi(self.m_info.star) + 1 then
    --             needNum = atoi(v.num)
    --         end
    --     end
    -- end
    local config = MagicManager:getMagicStarCfgByIDAndStar(self.m_skillId, atoi(self.m_info.star) + 1)
    if config then
        needNum = atoi(config.num)
    end

    local count = tinfo:call("getCNT")
    if count < needNum then
        --碎片不够 按钮不可用
        self.ui.m_nowButton:setEnabled(false)
    end
    self.ui.txt_needNum:setString(CC_ITOA_2K(count) .. "/" .. CC_CMDITOA(needNum))
    CCCommonUtilsForLua:call("createGoodsIcon", tonumber(goodsId), self.ui.node_needImg, CCSizeMake(40, 40))

    --显示最大等级、星级
    if MagicManager.m_magic_skill and MagicManager.m_magic_skill.k10 then
        local maxTbl = string.split(MagicManager.m_magic_skill.k10, "|")
        if maxTbl and #maxTbl == 2 then
            if tonumber(self.m_info.star) >= tonumber(maxTbl[2]) then
                --已达到最大星级 按钮不可用
                self.ui.txt_buttonContent:setString(getLang("176469"))
                self.ui.txt_needNum:setString("(max)")
                self.ui.m_nowButton:setEnabled(false)

                self.ui.node_left:setPositionX(0)
                self.ui.node_right:setVisible(false)
                self.ui.img_arrow:setVisible(false)
                self.ui.img_arrow2:setVisible(false)

                self.ui.txt_contentTitle2:setPositionY(self.ui.txt_contentTitle2:getPositionY() + 100)
                self.ui.m_titleTabTxt2:setPositionY(self.ui.m_titleTabTxt2:getPositionY() + 100)

                self.ui.txt_contentTitle1:setVisible(false)
                self.ui.m_titleTabTxt:setVisible(false)
                for i=1,5 do
                    if tonumber(self.m_info.star) >= i then
                        self.ui.node_star:getChildByTag(i):setVisible(true)
                        if tonumber(self.m_info.star) == i then
                            --显示粒子特效
                            self.ui.node_star:removeChildByTag(1000)
                            for j=1,2 do 
                                local particle = ParticleController:call("createParticleForLua", plistPath .. "modianshengxing" .. j)
                                if particle then
                                    particle:setContentSize(cc.size(1000, 1000))
                                    self.ui.node_star:addChild(particle)
                                    particle:setTag(1000)
                                    particle:setAnchorPoint(0, 0)
                                    particle:setPositionX(self.ui.node_star:getChildByTag(i):getPositionX())
                                    particle:setPositionY(self.ui.node_star:getChildByTag(i):getPositionY())
                                end
                            end
                        end
                    else
                        self.ui.node_star:getChildByTag(i):setVisible(false)
                    end
                end


                return
            end
        end
    end

    --star
    self.ui.node_star:removeChildByTag(1000)
    self.ui.node_star2:removeChildByTag(1000)
    for i=1,5 do
        if tonumber(self.m_info.star) >= i then
            self.ui.node_star:getChildByTag(i):setVisible(true)
            if not self.m_isFirstIn and  tonumber(self.m_info.star) == i then -- 显示特效
                for j=1,2 do -- 显示粒子特效
                    local particle = ParticleController:call("createParticleForLua", plistPath .. "modianshengxing" .. j)
                    if particle then
                        particle:setContentSize(cc.size(1000, 1000))
                        self.ui.node_star:addChild(particle)
                        particle:setTag(1000)
                        particle:setAnchorPoint(0, 0)
                        particle:setPositionX(self.ui.node_star:getChildByTag(i):getPositionX())
                        particle:setPositionY(self.ui.node_star:getChildByTag(i):getPositionY())
                    end
                end
            end
        else
            self.ui.node_star:getChildByTag(i):setVisible(false)
        end

        if tonumber(self.m_info.star) + 1 >= i then
            self.ui.node_star2:getChildByTag(i):setVisible(true)
            if not self.m_isFirstIn and  tonumber(self.m_info.star) == i - 1 then -- 显示特效
                for j=1,2 do -- 显示粒子特效
                    local particle = ParticleController:call("createParticleForLua", plistPath .. "modianshengxing" .. j)
                    if particle then
                        particle:setContentSize(cc.size(1000, 1000))
                        self.ui.node_star2:addChild(particle)
                        particle:setTag(1000)
                        particle:setAnchorPoint(0, 0)
                        particle:setPositionX(self.ui.node_star:getChildByTag(i):getPositionX())
                        particle:setPositionY(self.ui.node_star:getChildByTag(i):getPositionY())
                    end
                end
            end
        else
            self.ui.node_star2:getChildByTag(i):setVisible(false)
        end
    end
    self.m_isFirstIn = false

    local tempStarContent = ""
    local starDesc = self.m_starDescTbl[tonumber(self.m_info.star)]
    local starNowValue = self.m_starValueTbl[tonumber(self.m_info.star)]
    local starNowValueTbl = string.split(starNowValue, ";")
    tempStarContent = getLang(starDesc, starNowValueTbl[1], starNowValueTbl[2], starNowValueTbl[3], starNowValueTbl[4], starNowValueTbl[5])
    -- self.ui.m_titleTabTxt:setString(tempStarContent)

    --176596=（需佩戴可生效）
    if MagicManager.m_skillTbl[self.m_skillId] and MagicManager.m_skillTbl[self.m_skillId].wear and tonumber(MagicManager.m_skillTbl[self.m_skillId].wear) > 0 then
        --176597=（已激活）
        self.ui.m_titleTabTxt:setString(tempStarContent .. getLang("176597"))
    else
        self.ui.m_titleTabTxt:setString(tempStarContent .. getLang("176596"))
    end

    local starDesc2 = self.m_starDescTbl[tonumber(self.m_info.star) + 1]
    local starNowValue2 = self.m_starValueTbl[tonumber(self.m_info.star) + 1]
    local starNowValueTbl2 = string.split(starNowValue2, ";")
    tempStarContent = getLang(starDesc2, starNowValueTbl2[1], starNowValueTbl2[2], starNowValueTbl2[3], starNowValueTbl2[4], starNowValueTbl2[5])
    self.ui.m_titleTabTxt2:setString(tempStarContent)

    --176596=（需佩戴可生效）
    if MagicManager.m_skillTbl[self.m_skillId] and MagicManager.m_skillTbl[self.m_skillId].wear and tonumber(MagicManager.m_skillTbl[self.m_skillId].wear) > 0 then
        --176597=（已激活）
        self.ui.m_titleTabTxt2:setString(tempStarContent .. getLang("176597"))
    else
        self.ui.m_titleTabTxt2:setString(tempStarContent .. getLang("176596"))
    end

    local awaken = MagicManager.m_skillTbl[self.m_skillId].awaken
    MagicManager.setAwakeLv(self.ui.m_leftAwakeNode, self.ui.m_leftAwakeBgSpr, self.ui.m_leftAwakeLvSpr, awaken, 0.8, false)
    MagicManager.setAwakeLv(self.ui.m_rightAwakeNode, self.ui.m_rightAwakeBgSpr, self.ui.m_rightAwakeLvSpr, awaken, 0.8, false)
end

function MagicSkillUpStarPopView:onCloseButtonClick( )
    self:closeSelf()
end

function MagicSkillUpStarPopView:onClickInformation(  )
    Dprint("self.m_iconColor self.m_iconColor ", self.m_iconColor, self.m_skillType)
    MagicManager.getStaffMethodById(self.m_iconColor, self.m_skillId)
    self:onCloseButtonClick()
end

function MagicSkillUpStarPopView:onStarUpClick(  )
    MagicManager.upStarSkill(self.m_skillId)
end

function MagicSkillUpStarPopView:onEnter()
    Dprint("MagicSkillUpStarPopView:onEnter")
    UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.refreshSkillView, "magic.skill.refresh")
end

function MagicSkillUpStarPopView:onExit()
    Dprint("MagicSkillUpStarPopView:onExit")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "magic.skill.refresh")
end

return MagicSkillUpStarPopView