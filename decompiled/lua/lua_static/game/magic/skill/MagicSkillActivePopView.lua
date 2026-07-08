local MagicManager = require("game.magic.MagicManager")

MagicSkillActivePopView = class("MagicSkillActivePopView", function()
    return PopupBaseView:create()
end)
MagicSkillActivePopView.__index = MagicSkillActivePopView

local MagicSkillIconGrayBgTag = {
    [1] = "skillIconBg_lv_1.png", --lv
    [2] = "skillIconBg_lan_1.png", --lan
    [3] = "skillIconBg_zi_1.png", --zi
    [4] = "skillIconBg_cheng_1.png", --cheng
    [5] = "skillIconBg_huang_1.png", --huang
}

------------------------------------------ MagicSkillActivePopView：主界面 Start --------------------------------------------
function MagicSkillActivePopView:create(skillId)
    local view = MagicSkillActivePopView.new()
    Drequire("game.magic.skill.MagicSkillActivePopView_ui"):create(view, 0)
    if view:initView(skillId) == false then
        return nil
    end
    return view
end

function MagicSkillActivePopView:initView(skillId)
    Dprint("MagicSkillActivePopView:initView")
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.m_skillId = skillId
    self:refreshSkillView()
    return true
end

-- 刷新界面
function MagicSkillActivePopView:refreshSkillView()
    self.m_info = MagicManager.m_skillTbl[self.m_skillId]
    dump(self.m_info, "MagicSkillActivePopView:initView(tbl)")

    --UI
    self.m_nametxt = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "name")
    self.ui.m_objName:setString(getLang(self.m_nametxt))
    self.ui.m_titleLabel:setString(getLang("176463"))

    --star
    for i=1,5 do
        if tonumber(self.m_info.star) >= i then
            self.ui.node_starLeft:getChildByTag(i):setVisible(true)
        else
            self.ui.node_starLeft:getChildByTag(i):setVisible(false)
        end
    end

    --icon
    local iconTxt = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "icon") .. ".png"
    local frame = CCLoadSprite:call("getSF", iconTxt)
    if frame then
        self.ui.m_iconSprite:setSpriteFrame(frame)
    end
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_iconSprite, not self.m_info.isActived)

    -- level
    self.ui.txt_level:setString(self.m_info.level)

    --content
    local desc = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "desc")
    -- local magic_star = CCCommonUtilsForLua:getGroupByKey("magic_star")
    local starDesc = ""
    local starValue = ""
    local tempStarContent = ""
    -- value="1;1|2;2|3;3|4;4|5;5"
    --176460=被动技能：攻击玩家城堡时，我方行军速度提升{0}倍，所有士兵攻击速度提升{1}%，攻击伤害提升{2}%（需佩戴才可生效）
    -- for k,v in ipairs4ScatteredT(magic_star) do
    --     if tonumber(v.skill_id) == tonumber(self.m_skillId) and atoi(v.star) == atoi(self.m_info.star) then
    --         starDesc = v.description
    --         starValue = v.value
    --         break
    --     end
    -- end

    local config = MagicManager:getMagicStarCfgByIDAndStar(self.m_skillId, self.m_info.star)
    if config then
        starDesc = config.description
        starValue = config.value
    end

    local starNowValue = starDesc
    local starNowValueTbl = string.split(starValue, ";")
    tempStarContent = getLang(starDesc, starNowValueTbl[1], starNowValueTbl[2], starNowValueTbl[3], starNowValueTbl[4], starNowValueTbl[5])
    tempStarContent = getLang(desc) .. "\n" .. tempStarContent
    self.ui.m_titleTabTxt:setString(tempStarContent)

    --content 2
    --description="101555|101560" type="2" value="1|1"/>
    local nowLevelId = tonumber(self.m_skillId) + tonumber(self.m_info.level)
    local desContent = CCCommonUtilsForLua:getPropByIdGroup("magic_level", tostring(nowLevelId), "description")
    local valueContent = CCCommonUtilsForLua:getPropByIdGroup("magic_level", tostring(nowLevelId), "value")
    local contentType = tonumber(CCCommonUtilsForLua:getPropByIdGroup("magic_level", tostring(nowLevelId), "type"))
    local descTbl = string.split(desContent, "|")
    local valueTbl = string.split(valueContent, "|")
    local cellContentTbl = {}
    for i=1,#descTbl do
        local oneCellContentTbl = {}
        table.insert(oneCellContentTbl, descTbl[i])
        if contentType == 1 then
            table.insert(oneCellContentTbl, "0" .. "%")
            table.insert(oneCellContentTbl, valueTbl[i] .. "%")
        else
            table.insert(oneCellContentTbl, "0")
            table.insert(oneCellContentTbl, valueTbl[i])
        end
        table.insert(cellContentTbl, oneCellContentTbl)
    end
    self.ui:setTableViewDataSource('tbl_skill', cellContentTbl)

    --button
    self.ui.txt_buttonContent:setString(getLang("146314"))
    local goodsId = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "item_id")
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(goodsId))
    if tinfo == nil then
        return
    end
    local needNum = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "num")
    local count = tinfo:call("getCNT")
    self.ui.txt_needNum:setString(count .. "/" .. needNum)
    CCCommonUtilsForLua:call("createGoodsIcon", tonumber(goodsId), self.ui.node_needImg, CCSizeMake(40, 40))

    --技能背景读取动态资源
    local iconColor = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "color")
    local iconPicName = MagicSkillIconGrayBgTag[tonumber(iconColor)]
    local frame = CCLoadSprite:call("getSF", iconPicName)
    if frame then
        self.ui.img_skillIconBg:setSpriteFrame(frame)
    end
end

function MagicSkillActivePopView:onCloseButtonClick( )
    self:closeSelf()
end

function MagicSkillActivePopView:onStarUpClick(  )
    -- MagicManager.activeSkill(self.m_skillId)
    -- self:onCloseButtonClick( )
    CCSafeNotificationCenter:call("postNotification","guide_index_change", CCString:create("Magic_Active_ok"))
    local function fun(  )
        self.ui.m_nowButton:setEnabled(false)
        MagicManager.activeSkill(self.m_skillId)
        -- self:call("closeSelf")
        local delatTime1 = cc.DelayTime:create(1.5)
        local function CBfunc()
            self:showActiveAnimation()
        end
        local funcall1= cc.CallFunc:create(CBfunc)
        local function Closefunc()
            self:onCloseButtonClick()
        end
        local funcall2= cc.CallFunc:create(Closefunc)
        self:runAction(cc.Sequence:create(funcall1, delatTime1, funcall2))
    end
    YesNoDialog:call("show", getLang("176465", getLang(self.m_nametxt)), cc.CallFunc:create(fun))
end

function MagicSkillActivePopView:showActiveAnimation(  )
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
    for i=0,2 do -- 显示粒子特效
        local particle = ParticleController:call("createParticleForLua", plistPath .. "modianjihuo_" .. i)
        if particle then
            particle:setContentSize(cc.size(1000, 1000))
            self.ui.node_particle:addChild(particle)
        end
    end
end

function MagicSkillActivePopView:onEnter()
    Dprint("MagicSkillActivePopView:onEnter")
    UIComponent:call("showPopupView", 1)
end

function MagicSkillActivePopView:onExit()
    Dprint("MagicSkillActivePopView:onExit")
end

function MagicSkillActivePopView:getGuideNode( key )
    if key == "Magic_Active_ok" then -- 激活
        return self.ui.m_nowButton
    end
end

return MagicSkillActivePopView