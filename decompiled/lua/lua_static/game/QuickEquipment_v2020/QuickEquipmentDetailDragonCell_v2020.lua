--[[
    QuickEquipmentDetailCrownCell_v2020
    一键换装 - 龙Cell
]]


local QuickEquipmentDetailDragonCell_v2020 = class("QuickEquipmentDetailDragonCell_v2020",function ()
	return cc.Layer:create()
end)

local DragonColor={
    [1]="BG_jinengkuang_bai.png",
    [2]="BG_jinengkuang_lv.png",
    [3]="BG_jinengkuang_lan.png",
    [4]="BG_jinengkuang_zi.png",
    [5]="BG_jinengkuang_cheng.png",
    [6]="BG_jinengkuang_jin.png",
}

function QuickEquipmentDetailDragonCell_v2020:create(idx)
	local cell = QuickEquipmentDetailDragonCell_v2020.new()
	Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailDragonCell_v2020_ui"):create(cell)
	return cell 
end

function QuickEquipmentDetailDragonCell_v2020:refreshCell( info, idx )

	self.ui.m_nameLabel:setString(CCCommonUtilsForLua:call("getNameById", info.baseId))
	self.uuid = info.uuid
    self.baseId = info.baseId
    self.parentView = info.parentView
	self.ui.m_iconNode:removeAllChildren()
	
	self.ui.m_talentLabel:setString("power")
	local dragonInfo = DragonController:call("getDragonInfoByUuid", self.uuid)
    if dragonInfo == nil then
        return
    end
    self.ui.m_gradeSpr:setVisible(false)
    local level = dragonInfo:call("getLevel")
    self.ui.m_LvTxt:setString(getLang("169628",tostring(level)))
    self.ui.m_talentLabel:setString(CC_CMDITOA(dragonInfo:call("getPower")))

    local picName = dragonInfo:call("getHeadPic")
    local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName)
    if (sf) then
        self.ui.m_iconSprite:setSpriteFrame(CCLoadSprite:call("loadResource", picName))
        CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_iconSprite, 100, true)
    end
    --是否为升阶龙
    local dragonGrade = dragonInfo:call("getGrade")
    if dragonGrade >= 1 then
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("K_touxiangkuang02.png")
        if (sf) then
            self.ui.m_circleSpr:setSpriteFrame(CCLoadSprite:call("loadResource", "K_touxiangkuang02.png"))
        end
    end
    --是否已经升阶
    if DragonConfig:isUpgradeOpen(dragonInfo:call("getBaseId"), level) then
        local dragonStage = dragonInfo:call("getGrade")             --当前阶
        if dragonStage > 0 then
            self.ui.m_gradeSpr:setVisible(true)
        end
    end
    --切换底色
    local color = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", self.baseId, "color"))
    local sprBG = DragonColor[color+1]
    local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprBG)
    if sf then
        self.ui.m_colorSprite:setSpriteFrame(sf)
    end

    if self.parentView.m_dragonUuid ~= self.uuid then   	
    	CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_Button, "BTN_lvanniu.png")
    	self.ui.m_btnLabel:setString(getLang("4200140"))    -- 4200140=设为守护龙
    else
    	CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_Button, "BTN_huanganniu.png")
    	self.ui.m_btnLabel:setString(getLang("4200141"))    -- 4200141=取消守护龙
    end

end

function QuickEquipmentDetailDragonCell_v2020:onButtonClick()
    if self.parentView.m_dragonUuid ~= self.uuid then
        self.parentView.m_dragonUuid = self.uuid
    else
        self.parentView.m_dragonUuid = ""
    end
    if self.parentView:checkChanged() then
        self.parentView.saveBtn:setEnabled(true)
    else
        self.parentView.saveBtn:setEnabled(false)
    end
    CCSafeNotificationCenter:postNotification("msg.QuickEquipmentDetailDragonView_v2020.refresh")
end

function QuickEquipmentDetailDragonCell_v2020:onEnter()
end

function QuickEquipmentDetailDragonCell_v2020:onExit()
end

return QuickEquipmentDetailDragonCell_v2020