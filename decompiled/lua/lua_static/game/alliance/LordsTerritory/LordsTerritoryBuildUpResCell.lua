-- 建筑重装升级需要资源cell
local LordsTerritoryBuildUpResCell =class("LordsTerritoryBuildUpResCell",
    function()
        return cc.Layer:create()
    end
)

LordsTerritoryBuildUpResCell.__index = LordsTerritoryBuildUpResCell

local CELLTYPE = {
    RES = 0,   --资源
    ITEM = 1,  --道具
    BUILD = 2, --建筑
    TECH = 3,  --科技
}

function LordsTerritoryBuildUpResCell:create(idx)
    local ret = LordsTerritoryBuildUpResCell.new()
    require("game.alliance.LordsTerritory.LordsTerritoryBuildUpResCell_ui"):create(ret)
    return ret
end

function LordsTerritoryBuildUpResCell:refreshCell(info, idx)
    -- dump(info, "LordsTerritoryBuildUpResCell:refreshCell", 10)
    self.ltCtrl = require("game.alliance.LordsTerritory.LordsTerritoryController").getInstance()
    self.m_itemId = tonumber(info.itemId) or 0
    self.cellType = info.cellType
    self.cellInfo = info
    self.isSatisfy = false
    self:getInfoByCellType()
end

function LordsTerritoryBuildUpResCell:getInfoByCellType()
    if self.cellType == CELLTYPE.RES then
        self.cellInfo.pic = CCCommonUtilsForLua:call("getResourceIconByType", self.m_itemId)
        self.cellInfo.name = CCCommonUtilsForLua:call("getResourceNameByType", self.m_itemId)
        self.cellInfo.totalNum = CCCommonUtilsForLua:call("getCurResourceByType", self.m_itemId)
        self.cellInfo.des = CC_CMDITOA(self.cellInfo.totalNum) .. "/" .. CC_CMDITOA(self.cellInfo.itemNum)
        self.isSatisfy = (self.cellInfo.itemNum<=self.cellInfo.totalNum)
    elseif self.cellType == CELLTYPE.ITEM then
        local tInfo = ToolController:call("getToolInfoByIdForLua", self.m_itemId)
        if tInfo then
            self.cellInfo.pic = tInfo:getProperty("icon") .. ".png"
            self.cellInfo.name = tInfo:call("getName")
            self.cellInfo.totalNum = tInfo:call("getCNT")
            self.cellInfo.des = CC_CMDITOA(tonumber(self.cellInfo.totalNum)) .. "/" .. CC_CMDITOA(self.cellInfo.itemNum)
            self.isSatisfy = (self.cellInfo.itemNum<=self.cellInfo.totalNum)
        end 
    elseif self.cellType == CELLTYPE.BUILD then
        local buildData = self.cellInfo.buildData
        local buildType = tonumber(buildData.type) or 0
        local detailData = self.ltCtrl:getAllianceBuildInfoByType(buildType)
        self.cellInfo.pic = detailData.pic
        self.cellInfo.name = string.format("%s%s%s", getLang("3200096", buildData.need_num), getLang("350291", buildData.need_level), getLang(detailData.name))
        self.isSatisfy = (tonumber(buildData.need_num)<=tonumber(buildData.now_num)) and 
        (tonumber(buildData.need_level)<=tonumber(buildData.now_level))
    elseif self.cellType == CELLTYPE.TECH then
        self.cellInfo.pic = "book.png"
        self.cellInfo.name = getLang("624547", getLang(self.cellInfo.conData.name), self.cellInfo.conData.needLv)
        self.isSatisfy = (self.cellInfo.conData.needLv<=self.cellInfo.conData.nowLv)
    end

    self.ui.m_picNode:removeAllChildren()
    local pic = CCLoadSprite:call("createSprite", self.cellInfo.pic)
	CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 40, true)
    self.ui.m_picNode:addChild(pic)
    
    self.ui.m_nameLabel:setString(self.cellInfo.name)
    if self.ui.m_nameLabel:getContentSize().width > 170 and self.cellInfo.des then
        self.ui.m_nameLabel:setDimensions(170,0)
        self.ui.m_nameLabel:setSystemFontSize(16)
    else
        self.ui.m_nameLabel:setSystemFontSize(20)
        self.ui.m_nameLabel:setDimensions(0,0)
    end

    if self.cellInfo.des then
        self.ui.m_valueLabel:setString(self.cellInfo.des)
    else
        self.ui.m_valueLabel:setString("")
    end

    self.ui.m_yesSprite:setVisible(self.isSatisfy)
    self.ui.m_noSprite:setVisible(not self.isSatisfy)
    self.ui.m_btnGo:setVisible(not self.isSatisfy)
    self.ui.m_btnGo:setEnabled(not self.isSatisfy)
    local color1 = cc.c3b(255,255,255) -- 白
    local color2 = cc.c3b(255,0,0) -- 红
    local color3 = cc.c3b(184,172,132) -- 黄
    if self.isSatisfy then
        self.ui.m_nameLabel:setColor(color3)
        self.ui.m_valueLabel:setColor(color1)
    else
        self.ui.m_nameLabel:setColor(color2)
        self.ui.m_valueLabel:setColor(color2)
        -- 不满足条件时设置研究按钮不可点击
        CCSafeNotificationCenter:postNotification("MsgLordsTerritoryRefreshNotSatisfied")
    end
end

function LordsTerritoryBuildUpResCell:onEnterFrame()
end

function LordsTerritoryBuildUpResCell:onEnter()
end

function LordsTerritoryBuildUpResCell:onExit()
end

function LordsTerritoryBuildUpResCell:onClickBtnGo()
    if self.cellType == CELLTYPE.RES then
        PopupViewController:call("removeLastPopupView")
        local view = require("game.CommonPopup.UseResToolView"):create(self.m_itemId)
        PopupViewController:addPopupInView(view)
    elseif self.cellType == CELLTYPE.ITEM then
        if self.m_itemId == 36004110 then -- 税金
            PopupViewController:call("forceClearAll", true)
            
            local selfPoint = WorldController:call("getInstance"):getProperty("selfPoint")
            local selfIndex = WorldController:call("getIndexByPoint", selfPoint)
            local isInTheWorld = true
            if SceneController:call("getCurrentSceneId") == SCENE_ID_MAIN then
                isInTheWorld = false
            end

            local dict = CCDictionary:create()
            dict:setObject(CCString:create("AllianceTerritoryView"), "name")
            dict:setObject(CCString:create(tostring(selfIndex)), "index")
            dict:setObject(CCString:create(tostring(isInTheWorld)), "isInTheWorld")
            dict:setObject(CCString:create("1"), "tab")
            LuaController:call("openPopViewInLua", dict)

        else
            local ItemGetMethodView = require("game.CommonPopup.ItemGetMethodView")
            local view = ItemGetMethodView:create(self.m_itemId)
            PopupViewController:call("addPopupView", view)
        end
    elseif self.cellType == CELLTYPE.BUILD then
        if SceneController:call("getCurrentSceneId") ~= 11 then
            SceneController:call("gotoScene", 11)
        end
        PopupViewController:call("forceClearAll", true)
    elseif self.cellType == CELLTYPE.TECH then
        PopupViewController:call("removeLastPopupView")
        for i=1, #self.ltCtrl.m_buildInfo do
            local one_build = self.ltCtrl.m_buildInfo[i]
            if one_build.id == self.cellInfo.conData.id then
                local view = Drequire("game.alliance.LordsTerritory.LordsTerritoryBuildUpDetailView"):create(one_build)
                PopupViewController:call("addPopupView", view)
            end
        end
    end
end

return LordsTerritoryBuildUpResCell
