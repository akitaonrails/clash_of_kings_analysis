--[[
    QuickEquipmentDetailCrownCell_v2020
    一键换装 - 龙Cell
]]

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")

local QuickEquipmentDetailDragonCell_v2020_double = class("QuickEquipmentDetailDragonCell_v2020_double",function ()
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

function QuickEquipmentDetailDragonCell_v2020_double:create(idx)
	local cell = QuickEquipmentDetailDragonCell_v2020_double.new()
	Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailDragonCell_v2020_double_ui"):create(cell)
    
    cell:updateDragonUid()
	return cell 
end


function QuickEquipmentDetailDragonCell_v2020_double:updateDragonUid()
    self.dragonUuid = tostring(QuickEquipmentController_v2020.getInstance():getSettingDragonData()) or ""
    self.m_buildDragonUuid = tostring(QuickEquipmentController_v2020.getInstance():getSettingBuildDragonData()) or ""
end 
function QuickEquipmentDetailDragonCell_v2020_double:refreshCell( info, idx )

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
        self.ui.m_circleSpr:setSpriteFrame(CCLoadSprite:call("loadResource", "doubledragon_bg_icon_04.png"))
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

    self.ui.m_activeButtonBg:setVisible(false)
    self.ui.m_activeBuildButtonBg:setVisible(false)
    
    self:updateDragonUid()
    if self.uuid == self.dragonUuid then 
        self.ui.m_activeButtonBg:setVisible(true)
    end
    
    if self.uuid == self.m_buildDragonUuid then 
        self.ui.m_activeBuildButtonBg:setVisible(true)
    end
end

--激活守城龙
function QuickEquipmentDetailDragonCell_v2020_double:onActiveGarrisonBuildingClick()
    if self.parentView.m_dragonUuid == self.uuid then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52512731"))  --52512731=当前龙已设置为驻守龙
        return
    end

    if self.parentView.m_buildDragonUuid ~= self.uuid then
        self.parentView.m_buildDragonUuid = self.uuid
    end

    if self.parentView:checkChanged() then
        self.parentView.saveBtn:setEnabled(true)
    else
        self.parentView.saveBtn:setEnabled(false)
    end
    CCSafeNotificationCenter:postNotification("msg.QuickEquipmentDetailDragonView_v2020.refresh")
end

--激活守护龙
function QuickEquipmentDetailDragonCell_v2020_double:onButtonClick()
    if self.parentView.m_buildDragonUuid == self.uuid then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52512732")) --52512732=当前龙已设置为护成龙
        return
    end
    if self.parentView.m_dragonUuid ~= self.uuid then
        self.parentView.m_dragonUuid = self.uuid
    end
    
    if self.parentView:checkChanged() then
        self.parentView.saveBtn:setEnabled(true)
    else
        self.parentView.saveBtn:setEnabled(false)
    end
    CCSafeNotificationCenter:postNotification("msg.QuickEquipmentDetailDragonView_v2020.refresh")
end

function QuickEquipmentDetailDragonCell_v2020_double:onEnter()
   gNotifierCenter:listen("close_map_point_listView", self.closeMPointListView, self)
end

function QuickEquipmentDetailDragonCell_v2020_double:onExit()
   gNotifierCenter:ignore("close_map_point_listView", self.closeMPointListView, self)
end

return QuickEquipmentDetailDragonCell_v2020_double