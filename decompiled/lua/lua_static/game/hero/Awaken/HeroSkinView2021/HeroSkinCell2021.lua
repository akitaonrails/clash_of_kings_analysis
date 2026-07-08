
local HeroManager = require("game.hero.HeroManager")

local HeroSkinCell2021 = class("HeroSkinCell2021", cc.TableViewCell)

local HERO_BG = {
    "BG_yingxiongpinzhibeiban_bai.png",
    "BG_yingxiongpinzhibeiban_cheng.png",
    "BG_yingxiongpinzhibeiban_lv.png",
    "BG_yingxiongpinzhibeiban_lan.png",
    "BG_yingxiongpinzhibeiban_zi.png",
    "BG_yingxiongpinzhibeiban_jin.png",
}


function HeroSkinCell2021:create()
    local cell = HeroSkinCell2021.new()   
    return cell
end

function HeroSkinCell2021:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"HeroSkinCell2021.ccbi",0,nil,true,
    {"onClickGet", "onClickUse"})
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("190054"))  --激活
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("114045"))  --觉醒获得
    self.ui.m_Txtpermanent:setString(getLang("683611"))  -- 永久
    self.ui.m_isUsed:setString(getLang("683610"))
    
    self.skinManager = require("game.hero.HeroSkinManager").getInstance()
end

function HeroSkinCell2021:onEnter()
    self:onEnterFrame()
    local function update(dt) self:onEnterFrame(dt) end
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 1.0, false) 
end

function HeroSkinCell2021:onExit()
    cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)    
end

function HeroSkinCell2021:refreshCell(info, idx)
    self.info = info
    self.isClassic = info.isClassic or false
    local _heroId = self.info.hero_id
    self.ui.m_headFrame:setVisible(false)
    
    -- 设置背景
    local heroType = HeroManager.getHeroType(_heroId)
    local frame = CCLoadSprite:call("getSF", HERO_BG[atoi(heroType) + 1])
    if frame then
        self.ui.m_cellBg:setSpriteFrame(frame)
    end

    -- 设置头像
    self.ui.m_picNode:removeAllChildren()
    local spr = self:createHeroHead()
    if spr then
        spr:setScale(1.2)
        self.ui.m_picNode:addChild(spr)      
    end

    --设置 时装相关
    self.ui.m_skinName:setString(getLang(self:getSkinName()))

    self.ui.m_useBtn:setVisible(false)
    self.ui.m_getBtn:setVisible(false)
    self.ui.m_permanentNode:setVisible(false)
    self.ui.m_isUsed:setVisible(false)
    -- 经典时装  默认 穿戴
    if self.isClassic then   
        self.ui.m_getBtn:setVisible(false)
        if self.skinManager:hasEquipSkin(self.info.hero_id) then            
            self.ui.m_useBtn:setVisible(true)
        else            
            self.ui.m_isUsed:setVisible(true)
        end    
        self.ui.m_permanentNode:setVisible(true)
    -- 其他时装       
    else
        local _skinMap = self.skinManager:getHeroSkinMap(_heroId)
        local _skinInfo = _skinMap[self.info.id]
        local nowTime = GlobalData:call("getTimeStamp")
        if ( nowTime < atoi(_skinInfo.endTime) or atoi(_skinInfo.endTime) < 0) and atoi(_skinInfo.state) == HeroSkinState.EquipOn then            
            self.ui.m_permanentNode:setVisible(true)
        end        
        --穿戴
        if atoi(_skinInfo.state) == HeroSkinState.EquipOn then            
            self.ui.m_isUsed:setVisible(true)
        --未穿戴
        elseif atoi(_skinInfo.state) == HeroSkinState.Free then
            self.ui.m_useBtn:setVisible(true)
        --未激活
        elseif atoi(_skinInfo.state) == HeroSkinState.UnActive then
            self.ui.m_getBtn:setVisible(true)
            if self.info.awaken_frame and self.info.awaken_frame == "1" then
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("683609"))
            else
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("114045")) --获取
            end            
        else
            self.ui.m_getBtn:setVisible(false)
        end

        -- 这个时装是觉醒时装，英雄觉醒后给的时装
        if self.info.awaken_frame and self.info.awaken_frame == "1" then
            self.ui.m_headFrame:setVisible(true)
            local headFrame = HeroManager.getHeroAwakeHeadFrame(1, 1)
            self.ui.m_headFrame:setSpriteFrame(CCLoadSprite:call("loadResource", headFrame))            
        end
        
    end

    local beSelected = self.info.select(self)
    if beSelected then
        self:select()
    else
        self:unSelect()
    end    
end

-- 创建皮肤对应的头像
function HeroSkinCell2021:createHeroHead()
    local _heroId = self.info.hero_id
    local _skinId = self:getSkinId()
    local heroHeadPic = HeroManager.getHeroHeadPicName(tostring(_heroId), _skinId, self.isClassic)
    local spr = CCLoadSprite:createSprite(heroHeadPic)
    spr:setAnchorPoint(cc.p(0.5, 0))
    return spr
end

function HeroSkinCell2021:onEnterFrame(dt)
    if self.isClassic then
        return 
    end

    local skinData = self:getSkinData()
    if skinData then
        if atoi(skinData.endTime) > 0 then
            local nowTime = GlobalData:call("getTimeStamp")
            local remain = atoi(skinData.endTime) - nowTime
            if remain > 0 then
                self.ui.m_remainNode:setVisible(true)
                self.ui.m_remainTimeTxt:setString(getLang("164537", format_time(remain)))
            end
        elseif atoi(skinData.endTime) < 0 then
            self.ui.m_remainNode:setVisible(true)
            self.ui.m_remainTimeTxt:setString(getLang("101502"))
        else
            self.ui.m_remainNode:setVisible(false)
        end
    end
    
    self.skinManager:updateHeroSkinMap(self.info.hero_id)
end

-- 激活操作
function HeroSkinCell2021:onClickUse()

    -- 经典时装 一个操作 
    if self.isClassic then 
        if self.skinManager:hasEquipSkin(self.info.hero_id) then
            self.skinManager:equipSkin(self.info.hero_id, "-1")
        end        
        return
    end

    -- 其他时装
    local _skinMap = self.skinManager:getHeroSkinMap(self.info.hero_id)
    local _skinInfo = _skinMap[self.info.id]
    if atoi(_skinInfo.state) == HeroSkinState.Free then
        self.skinManager:equipSkin(self.info.hero_id, self.info.id)
    end
end

-- 获取操作
function HeroSkinCell2021:onClickGet()

     -- 经典时装 一个操作 
    if self.isClassic then 
        return
    end

    -- 其他时装
    local _skinMap = self.skinManager:getHeroSkinMap(self.info.hero_id)
    local _skinInfo = _skinMap[self.info.id]

    if atoi(_skinInfo.state) == HeroSkinState.UnActive then    
        local items = self.skinManager:getActiveItems(self.info.id)
        if #items > 0 then
            local view = Drequire("game.CommonPopup.CommonUseItemView"):create(items)
            PopupViewController:addPopupView(view)
        else
            local itemId = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", self.info.id, "get_item_id")
            local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
            local view = ItemGetMethodView:create(atoi(itemId))
            PopupViewController:addPopupView(view) 
        end
    end

end


function HeroSkinCell2021:select()
    local sc = cc.ScaleTo:create(0.2, 0.8)
    self.ui.m_nodeCell:runAction(sc)
end

function HeroSkinCell2021:unSelect()
    self.ui.m_nodeCell:setScale(0.75)
end

function HeroSkinCell2021:getSkinId()
    return self.info.id .. ""
end


function HeroSkinCell2021:isClassicSkin()
    return self.isClassic
end

function HeroSkinCell2021:getSkinName()
    if self:isClassicSkin() then        
        return "101474"
    else
        return self.info.dialog_id
    end    
end

function HeroSkinCell2021:getItemId()
    if self.isClassic then
        return AvatarType_HeroSkin
    else
        local slots = splitString(self.info.status_id, ";")
        local statusId = slots[#slots]
        return atoi(CCCommonUtilsForLua:getPropByIdGroup("status", statusId, "itemId"))
    end
end


function HeroSkinCell2021:getSkinData()
    return self.info
end

return HeroSkinCell2021
