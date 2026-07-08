--[[ 
    战报详情：英雄单元
    @author: Awen
    @date: 2020-05-18
 ]]
local MailBattleReportDetailHeroCell = class("MailBattleReportDetailHeroCell", function() return CCLayer:create() end)
local SKILL_HEIGHT = 60
local SKILL_COL = 7

function MailBattleReportDetailHeroCell.create(data)
    local cell = MailBattleReportDetailHeroCell.new()
    Drequire("game.Mail.detail.MailBattleReportDetailHeroCell_ui"):create(cell, 0)
    cell:initView(data)
    return cell
end

function MailBattleReportDetailHeroCell:initView(data)
    -- dump(data, "MailBattleReportDetailHeroCell:initView")
    self.data = data

    -- 头像
    local pic = CCCommonUtilsForLua:call("getPropByIdGroup","general_base",data.id,"pic")
    local picPath = nil
    if isFunOpenByKey("hero_avatar_chuzheng") and not string.isNilOrEmpty(data.skinId) then
        picPath = string.format("%s_%s.png", pic, data.skinId)
    else
        picPath = string.format("%s.png", pic)
    end
    if CCLoadSprite:call("getSF", picPath) == nil then
        picPath = "hero_head_1.png"
    end
    local icon = CCLoadSprite:createSprite(picPath)
    icon:setScale(0.8)
    self.ui.m_nodeIcon:addChild(icon)
    -- 等级
    self.ui.m_labelLevel:setString(string.format("Lv%s", data.level))
    -- 名字
    local name = CCCommonUtilsForLua:call("getPropByIdGroup","general_base",data.id,"name")
    self.ui.m_labelName:setString(getLang(name))

    if table.isNilOrEmpty(data.skillHits) then
        local title = CCCommonUtilsForLua:call("getPropByIdGroup","general_base",data.id,"title")
        self.ui.m_labelTitle:setString(getLang(title))
    else
        local index = 0
        for i,v in ipairs(data.skillHits or {}) do
            for kk,vv in pairs(v or {}) do
                local report_show = CCCommonUtilsForLua:call("getPropByIdGroup","general_skill",kk,"report_show")
                if report_show and "1" == report_show then
                    local iconPath = CCCommonUtilsForLua:call("getIcon", kk)
                    local iconSpr = CCLoadSprite:createSprite(iconPath)
                    CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, 47)
                    local x = math.floor(index % SKILL_COL) * SKILL_HEIGHT
                    local y = math.floor(index / SKILL_COL) * SKILL_HEIGHT
                    iconSpr:setPosition(ccp(x, -y))
                    CCCommonUtilsForLua:setSpriteGray(iconSpr, not vv)
                    self.ui.m_nodeSkillHits:addChild(iconSpr)
                    index = index + 1
                end
            end
        end
        local offset = self:getExtHeight()
        if offset ~= 0 then
            self.ui.m_nodeRoot:setPositionY(offset)
            self.ui.m_sprLine:setPositionY(-offset)
        end
    end
    self:updatePet()
end

function MailBattleReportDetailHeroCell:updatePet()
    -- 宠物
    local originData = self.data.originData
    local heroId = self.data.id
    local unLockStage = CCCommonUtilsForLua:call("getPropByIdGroup","general_base",tostring(heroId), "bind_pet_awaken_level")
    local awakeLevel = tonumber(originData.awakeLevel or -1)
    if string.isNilOrEmpty(unLockStage) then
        self.ui.m_petNode:setVisible(false)
        return
    end
    unLockStage = tonumber(unLockStage)
    local dialog = ''
    self.ui.m_sprPetLock:setVisible(false)
    if awakeLevel == HeroAwakeLevel.LV_NONE or awakeLevel<unLockStage then
        -- 未开启
        dialog = getLang('52237484', unLockStage)--52237484=魔宠军团技能\n英雄觉醒后开启
        self.ui.m_sprPetLock:setVisible(true)
    else
        local nightPet = originData.nightPet
        if string.isNilOrEmpty(nightPet) then
            dialog = getLang('52237485') -- 52237485=未携带魔宠
        else
            local configModel = NCPetController:getInstance():getConfigModel()
            NCPetController:getInstance():loadRes()
            local baseConfig = configModel:getNightPetConfigById(nightPet)
            local icon = CCLoadSprite:createSprite(string.format("%s.png", baseConfig.icon))
            icon:setScale(0.6)
            self.ui.m_petNodeIcon:addChild(icon)
            dialog = getLang(baseConfig.name)
        end
    end
    self.ui.m_lblPet:setString(dialog)
end

function MailBattleReportDetailHeroCell:setTextColor(color)
    self.ui.m_labelName:setColor(color)
    self.ui.m_labelTitle:setColor(color)
    self.ui.m_lblPet:setColor(color)
end

function MailBattleReportDetailHeroCell:getExtHeight()
    if table.isNilOrEmpty(self.data.skillHits) then
        return 0
    else
        return math.floor((#self.data.skillHits) / SKILL_COL) * SKILL_HEIGHT
    end
end

return MailBattleReportDetailHeroCell