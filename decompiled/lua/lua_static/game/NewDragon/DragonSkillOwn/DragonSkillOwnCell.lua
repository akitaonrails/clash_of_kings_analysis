-- @Author:fenghaibin 
-- @Date: 2022-03-30
-- @Description: 龙技能列表Cell
local DragonSkillOwnCell = class("DragonSkillOwnCell", cc.TableViewCell)
local DragonSkillUtils = Drequire('game.NewDragon.DragonSkillUtils')
local DSAdvanceMgrIns = require("game.NewDragon.DragonSkillAdvanced.DragonSkillAdvancedMgr").getInstance()
local MAX_STAR = 6
function DragonSkillOwnCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"DragonSkillOwnCell.ccbi",0,viewSize,true,
    {'onClickSelect','onClickUpgrade','onClickAdvanced','onClickResolve','onClickBtnLock'})
    self.ui.m_btnSelect:setSwallowsTouches(false)
    self:initStaticTxt()
    local curLanguage = LocalController:call("getLanguageFileName")
    if curLanguage == "zh_CN" then
        local picFrame = utils.getSafeSpriteFrame( "cn_newicon.png", "NewProp_2.png" )
        if picFrame then
            self.ui.m_sprNewIcon1:setSpriteFrame(picFrame)
            self.ui.m_sprNewIconBg1:setSpriteFrame(picFrame)
        end
    end
end

function DragonSkillOwnCell:initStaticTxt()
    local staticTextArr = {
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end
    local buttonTextArr = {
        {self.ui.m_advancedBtn, getLang('190010')},
        {self.ui.m_resolveBtn, getLang('221000')},
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end
end

function DragonSkillOwnCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    -- 页面偏移
    local isSelected = idx == info.selectIdx
    self.ui.m_selectSpr:setVisible(isSelected)
    self.ui.m_desNode:setVisible(isSelected)
    self.ui.m_btnSelect:setEnabled(not isSelected)
    self.ui.m_arrowSpr:setVisible(isSelected)
    local root_offset_y = info.inSelectRow and 200 or 0
    self.ui.m_root:setPositionY(root_offset_y)
    local des_offset_x = -math.mod(idx,4) * 150
    self.ui.m_desNode:setPositionX(des_offset_x)
    self.m_isSelected = isSelected

    self:setData(info.skillData)
end

function DragonSkillOwnCell:setData(param)
	self.m_skillId = param.skillId
	local skillInfo = DragonController:call("getDragonSkillInfoByUuid", tostring(self.m_skillId))
	if skillInfo == nil then
		return
	end
    local itemId = param.itemId
     --品阶背景icon
    DragonSkillUtils.setAdvancedLevelBg(self.ui.m_advancedBg,param.advancedLevel,CCSize(175,220))
    self.ui.m_advancedBg:setVisible(param.advancedLevel > 0)
    local advancedBtnShow = DSAdvanceMgrIns:checkIsAdvancedSkill(itemId)
    self.ui.m_advancedBtn:setVisible(advancedBtnShow)
    if advancedBtnShow and param.canAdvanced == nil then
        param.canAdvanced = DSAdvanceMgrIns:checkCanAdvanced(param)
    end

    self.ui.m_picNode:removeAllChildren()
    DragonSkillUtils.createDragonSkillCircleIcon(self.ui.m_picNode, itemId, 70, {
        is_bling = param.canAdvanced
    })

	local name = skillInfo:call("getName")
    local skillLevel = atoi(param.level)
    local levelStr = "Lv."..tostring(skillLevel)
    local ownerId = param.ownerId
	self.ui.m_levelLabel:setString(levelStr)
	self.ui.m_nameLabel:setString(name)
    if self.m_isSelected then
        self.ui.m_resolveBtn:setVisible(false)
        self.ui.m_advancedBtn:setPositionY(-60)
        self.ui.m_resolveBtn:setPositionY(-120)
        self.ui.m_upgradeBtn:setVisible(true)
        if DragonSkillUtils.checkDragonSkillCanResolve(self.m_skillId) then
            self.ui.m_resolveBtn:setVisible(true)
            local pos_y = advancedBtnShow and -120 or -60
            self.ui.m_resolveBtn:setPositionY(pos_y)
        end
        
        local maxLevel = atoi(skillInfo:call("getMaxLv"))
        local strenLevel = atoi(param.strenLevel)
        local descDialog = luaXmlController:getPropByIdGroup("dragon_skill", itemId, "desc")
        local descNum = DragonController:getDragonSkillDescValue(itemId, skillLevel, true, true)
        local advanced_level = tonumber(luaXmlController:getPropByIdGroup("dragon_skill", param.itemId, "advanced_level"))
        local boost_level = luaXmlController:getPropByIdGroup("dragon_skill", param.itemId, "boost_level")
        self.ui.m_sprNode:removeAllChildren()
        self.ui.m_strengthLabel:setString("")
        self.ui.m_strenStarBG:setVisible(false)
        local btn1Str = skillLevel >= maxLevel and "MAX" or getLang("164824") 
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_upgradeBtn, btn1Str)
        self.ui.m_upgradeBtn:setEnabled(skillLevel < maxLevel)
        self.m_canStrength = false
        if boost_level ~= "" and skillLevel >= maxLevel then 
            local maxStrenLv = tonumber(boost_level)
            local btn2Str = strenLevel >= maxStrenLv and "MAX" or getLang("5000030")
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_upgradeBtn, btn2Str)
            self.ui.m_upgradeBtn:setEnabled(strenLevel < maxStrenLv)
            if advancedBtnShow and strenLevel >= maxStrenLv then
                self.ui.m_upgradeBtn:setVisible(false)
                local btnOffsetY = strenLevel >= maxStrenLv and 60 or 0
                self.ui.m_advancedBtn:setPositionY(self.ui.m_advancedBtn:getPositionY() + btnOffsetY)
                self.ui.m_resolveBtn:setPositionY(self.ui.m_resolveBtn:getPositionY() + btnOffsetY)
            end
            local maxStarNodeNum = DragonSkillUtils.getAdvancedLevelUIStar(advanced_level) or tonumber(boost_level)
            for i = 1, MAX_STAR do
                local starBg = self.ui['m_starBg'..i]
                starBg:setVisible(i <= maxStarNodeNum)
            end
            self.ui.m_strenStarBG:setVisible(true) 
            self.m_canStrength = true
            if strenLevel > 0 then           
                self.ui.m_strengthLabel:setString(_lang_1("139247", string.format(" Lv.%d", strenLevel)))    --139247=强化 +{0}
                self.ui.m_sprNode:setPositionX(self.ui.m_strengthLabel:getContentSize().width + 80)
                self.ui.m_strenStarBG:setPositionX(self.ui.m_sprNode:getPositionX())
                DragonSkillUtils.setProgressTimer(strenLevel,maxStrenLv,maxStarNodeNum,self.ui.m_sprNode)   
            elseif skillLevel >= maxLevel then
                self.ui.m_strengthLabel:setString(getLang("5200105", ""))
                self.ui.m_sprNode:removeAllChildren()
            end
            local buffTbl = DragonActiveSkillManager.getInstance():processStrenBuff(itemId) or {}
            if #buffTbl ~= 0 then
                local currentBuff = buffTbl[strenLevel]     
                for k,v in pairs(currentBuff or {}) do
                    if k == descDialog then
                        local showPer = string.find(descNum,"%%") and "%" or ""
                        descNum = string.gsub(descNum,"%%","")
                        v = string.gsub(v,"%%","")
                        descNum = tostring(atoi(descNum) + atoi(v)) .. showPer
                    end
                end
            end
        end
        local skillDesc = DragonController:getDragonSkillDesc(getLang(descDialog), tostring(descNum), itemId)
        self.ui.m_skillDesc:setString(skillDesc)
    end

    -- 是否装备中
    self.ui.m_dragonIcon:removeAllChildren()
    self.ui.m_equipLabel:setVisible(false)
    if not string.isNilOrEmpty(ownerId) then
        self.ui.m_equipLabel:setVisible(true)
        local dragonInfo = DragonController:call("getDragonInfoByDragonBaseId", ownerId)
        self.ui.m_equipLabel:setString(getLang(dragonInfo:call('getName')) .. getLang('52512323'))
        local headPic = dragonInfo:call("getHeadPic")
        local spritePic = CCLoadSprite:call("createSprite", headPic)
        self.ui.m_dragonIcon:addChild(spritePic)
        local color = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", ownerId, "color"))
        DragonSkillUtils.setCircleColorBg(self.ui.m_dragonIcon, color, 150)
    end

    local dragonSkillSuitId = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", param.itemId, "dragon_skill_suit_id")
    local dragonSkillSuitIcon = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", param.itemId, "dragon_skill_suit_icon")
    if dragonSkillSuitId ~= nil and dragonSkillSuitId ~= "" then
        self.ui.m_nodeSuit:setVisible(true)
        self.ui.m_sprSuit:setSpriteFrame(CCLoadSprite:call("loadResource", dragonSkillSuitIcon .. ".png"))
    else
        self.ui.m_nodeSuit:setVisible(false)
    end

    --显示技能锁
    self.isLock = skillInfo:call("getLock")
    if param.belongId ~= "all" then
        self.isLock = 1
    end
    local suoPicName = self.isLock == 1 and "ICON_suo01.png" or "ICON_suo02.png"
    local suoSpr = CCLoadSprite:call("createSprite",suoPicName)
    CCCommonUtilsForLua:call("setSpriteMaxSize", suoSpr, 50, true)
    suoSpr:setPosition(ccp(40,40))
    self.ui.m_picNode:addChild(suoSpr)

    --是否是新的龙技能
    self.ui.m_isNewNode:setVisible(param.isNew)
end

function DragonSkillOwnCell:onClickSelect()
    self.m_info.parentIns:resetSelectCell(self.m_idx)
end

function DragonSkillOwnCell:onClickUpgrade()
    local params = {
        uuid = self.m_skillId
    }
    --2是强化，1是升级
    local opentype = self.m_canStrength and 2 or 1 
    DragonManager.openDragonSkillUpgrade(params,opentype)
end

function DragonSkillOwnCell:onClickAdvanced()
    local skillData = self.m_info.skillData
    local view = Drequire("game.NewDragon.DragonSkillAdvanced.DragonSkillAdvancedSubView"):create(skillData)
    PopupViewController:addPopupView(view)
end

-- 原生、锁定或装备中不可分解
function DragonSkillOwnCell:onClickResolve()
    if DragonSkillUtils.checkDragonSkillCanResolve(self.m_skillId) then
        local function doResolve(  )
            DSAdvanceMgrIns:reqResolveSkill({self.m_skillId})
        end
        local warningTips = getLang('52512375')
        YesNoDialog:call("showYesNoFun", warningTips, cc.CallFunc:create(doResolve), getLang("confirm"), nil, getLang("cancel_btn_label"))
    else
        YesNoDialog:call("show", getLang('52034814'))
    end
end

function DragonSkillOwnCell:onClickBtnLock()
    local skillData = self.m_info.skillData
    if skillData and skillData.belongId ~= "all" and self.isLock == 1 then
        local dragonInfo = DragonController:call("getDragonInfoByDragonBaseId", skillData.belongId)
        LuaController:flyHint("", "", getLang("52512329",getLang(dragonInfo:call('getName'))))
        return
    end
    local lock = 0 --0:加锁；1:解锁
    if self.isLock == 1 then
        lock = 1 
    end
    local cmd = NewDragonSkillLockCmd.create(lock, {self.m_skillId})
    cmd:send()
end

function DragonSkillOwnCell:setShowValue(descDialog, value)
    self.ui.m_skillDesBase:removeAllChildren()
    local text = '<s 18><c ECDCAAFF>' .. getLang(descDialog, '<s 18><c 84e9aaff>' .. tostring(value) .. '<s 18><c ECDCAAFF>')
    local contentLabel = IFHyperlinkText:call("create",text,cc.size(380,0), false, false)
    contentLabel:setAnchorPoint(ccp(0,0.5))
    self.ui.m_skillDesBase:addChild(contentLabel)
end

return DragonSkillOwnCell
