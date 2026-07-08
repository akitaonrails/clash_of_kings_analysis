-- 天空之境-选择cell
local TheHeavensSelectCell = class("TheHeavensSelectCell", cc.TableViewCell)
local HeroManager = require("game.hero.HeroManager")

function TheHeavensSelectCell:create()
    local ret = TheHeavensSelectCell.new()
    Drequire("game.TheHeavens.TheHeavensSelectCell_ui"):create(ret)
	if ret:initView() then
        return ret
    end
    return nil
end

function TheHeavensSelectCell:initView()
    self.level = ""
    local dragonConfig = DragonController:call("getInstance"):call("getDragonDataConfig")
    self.dragonLimitLv = #dragonConfig > 5 and tonumber(dragonConfig[6]) or -1
    self.ui.m_selectBtn:setSwallowsTouches(false)
    return true
end

function TheHeavensSelectCell:refreshCell(info, idx, m_type, m_ignoreState, selectedTbl, m_isFormation)
    self.m_info = info
    self.m_idx = idx
    self.m_id = info.id
    self.m_type = m_type
    self.m_selectedTbl = selectedTbl
    
    if self.m_type == SOILDERTYPE.DRAGON then -- 龙
        self:setDataDragon(info, idx)
    else  -- 英雄
        self:setDataHero(info, idx)
        if idx == 0 then
            LuaScriptGuideController:getInstance():addUI("SkyExplore_Hero_item_1", self.ui.m_selectBtn) 
        end
    end
end

function TheHeavensSelectCell:checkSelected(targetId)
    local one = table.find(self.m_selectedTbl,function(cur)
        return cur == targetId
    end)
    local isSelected = one~=nil
    return isSelected
end

function TheHeavensSelectCell:setDataHero(heroInfo, idx)
    if not heroInfo then
        return
    end 
    -- 背景
    local heroType = heroInfo.type
    local heroBgName = HeroManager.getHeroColorBgByType(heroType)
    local frame = CCLoadSprite:call("getSF", heroBgName)
    if frame then
        self.ui.m_bg:setSpriteFrame(frame)
    end
    -- 名称
    self.ui.m_nameLabel:setString(getLang(heroInfo.name))
    -- 等级
    self.level = heroInfo.level
    self.ui.m_lvLabel:setString(string.format("Lv.%d", heroInfo.level))
    -- 头像-英雄换装
    self.ui.m_picNode:removeAllChildren()
    local heroId = heroInfo.id
    local spr = HeroManager.createHeroHead(heroId)
    if spr then
        spr:setScale(1.2)
        self.ui.m_picNode:addChild(spr)      
    end
    -- 是否选中
    self.isSelected = self:checkSelected(heroId)
    self.ui.m_yesSpr:setVisible(self.isSelected)
    -- 设置子类
    local subtypeSpr = CCLoadSprite:createSprite(HeroManager.getHeroSubTypePic(heroInfo.subtype))
    if subtypeSpr then
        self.ui.m_nodeSubType:removeAllChildren()
        subtypeSpr:setScale(0.5)
        self.ui.m_nodeSubType:addChild(subtypeSpr)
    end
end

function TheHeavensSelectCell:setDataDragon(m_dragonInfo, m_dragonIndex)
    if not m_dragonInfo then
        return
    end
    local nameStr = m_dragonInfo:call("getName")
    nameStr = getLang(nameStr) or ""
    self.ui.m_nameLabel:setString(nameStr)
    self.ui.m_nameLabel:setColor(cc.c3b(198,165,108))
    local baseId = m_dragonInfo:call("getBaseId") 
    self.m_id = baseId
    local level = m_dragonInfo:call("getLevel")
    self.level = level
    self.ui.m_lvLabel:setString(string.format("Lv.%d", level))
    local picName = m_dragonInfo:call("getHeadPic")
    local headSpr = CCLoadSprite:call("createSprite", picName) 
    if headSpr then
        headSpr:setScale(1.05)
        headSpr:setPositionY(85)
        self.ui.m_picNode:removeAllChildren()
        self.ui.m_picNode:addChild(headSpr)
    end
    self.isSelected = self:checkSelected(baseId)
    self.ui.m_yesSpr:setVisible(self.isSelected)
    --切换底色
    local sprBG = DragonManager.getDragonColorBgById(baseId, false)
    local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprBG)
    if sf then
        self.ui.m_bg:setSpriteFrame(sf)
    end
end

function TheHeavensSelectCell:onClickSelect()
    if self.m_type == SOILDERTYPE.DRAGON then -- 龙
        if self.dragonLimitLv ~= -1 and atoi(self.level)<self.dragonLimitLv then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang_1("169043", self.dragonLimitLv)) 
            return
        end
    else  -- 英雄
        local battle = tonumber(self.m_info["battle"])
        if battle ~= 1 then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("169683")) 
            return
        end
    end
    self.isSelected = not self.isSelected

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(self.m_id), "id")
    dict:setObject(CCBool:create(self.isSelected), "isSelected")
    dict:setObject(CCString:create(self.m_type), "type")
    CCSafeNotificationCenter:postNotification("MsgTheHeavensSelectCell", dict)
end

return TheHeavensSelectCell

