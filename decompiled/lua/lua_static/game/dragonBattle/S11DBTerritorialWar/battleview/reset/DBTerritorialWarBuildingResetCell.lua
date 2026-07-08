--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                            重置面板 cell                                     *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBTerritorialWarBuildingResetCell = class("DBTerritorialWarBuildingResetCell", function () 
    return cc.Layer:create() 
end)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBuildingResetCell:create()
	local view = DBTerritorialWarBuildingResetCell.new()
	Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.reset.DBTerritorialWarBuildingResetCell_ui"):create(view, 1)
	return view
end

 --[[********************************************************************************************
 * refreshCell -- 刷新                                                                          *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBuildingResetCell:refreshCell(info, idx)
    self.data = info 

    -------- button -------
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_resetBtn, getLang("52525331")) --52525331=重置
    self.ui.m_resetBtn:setEnabled(DBTerritorialWarController.getInstance():getSelfCampId()~=tonumber(info.campId) and tonumber(info.campId)~= tonumber(DBTerritorialWarController.CampType.NONE))

    -------- Position -------
    -- local backText = "<s 20><c FEEC51ff><h (" .. info.x .. ".".. info.y .. ")@1>"
    -- local backLabel = IFHyperlinkText:call("create",backText,cc.size(450,0),true)
    -- backLabel:setAnchorPoint(cc.p(0.5,0.5))
    
    -- backLabel:setPosition(0,0)
    -- local function onGotoMap() 
    --     self:onGotoMapClick() 
    -- end
    -- local handlerBack = self:registerHandler(onGotoMap)
    -- backLabel:call("SetHyperlinkTextClickLuaCallback", handlerBack)
    local posStr   = "(" .. info.x .. ".".. info.y .. ")"
    local backLabel = cc.Label:createWithSystemFont(posStr, "Helvetica", 20, cc.size(0.0,0))
    backLabel:setColor(cc.c3b(254,236,81))
    backLabel:setAnchorPoint(cc.p(0.5,0.5))
    self.ui.m_back:removeAllChildren()
	self.ui.m_back:addChild(backLabel)

    -------- name -------
    local config = DBTerritorialWarController.getInstance():getBuildingConfig(info.buildingId)
	if config ~= nil then
		self.ui.m_buildName:setString(getLang(config.name))
	end

    -------- icon -------
    self.ui.m_buildIcon:removeAllChildren()
	if config ~= nil then
		local spr = CCLoadSprite:createSprite(config.icon..".png")
        spr:setAnchorPoint(ccp(0.5,0.5))
        CCCommonUtilsForLua:call('setSpriteMaxSize', spr, 78, true)
        self.ui.m_buildIcon:addChild(spr)
	end

    -------- touch 信息弹窗 -------
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchEnded(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchlayer:setTouchEnabled(true)
    self.ui.m_touchlayer:registerScriptTouchHandler(onTouch)
	self.ui.m_touchlayer:setSwallowsTouches(false)
end

 --[[********************************************************************************************
 * onTouchBegan -- 开始点击，弹出信息弹窗                                                          *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBuildingResetCell:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_touchlayer, x, y) then 
        local config    = DBTerritorialWarController.getInstance():getBuildingConfig(self.data.buildingId)
        local name      = getLang(config.name).."(".. self.data.x .. ",".. self.data.y..")"
        local armyNum   = getLang("52525328")..": "..self.data.armyNum -- 52525328=守军数量
        local juse      = "52525329" -- 52525329=敌方
        local juseColor = cc.c3b(209, 19, 1)

        if tonumber(self.data.campId) == DBTerritorialWarController.getInstance():getSelfCampId() then 
            juse      = "52525330" -- 52525330=我方
            juseColor = cc.c3b(19, 112, 27)
        elseif tonumber(self.data.campId) == tonumber(DBTerritorialWarController.CampType.NONE) then
            juse      = "52525447" --52525447=中立
            juseColor = cc.c3b(88, 88, 88)
        end

        local curView = PopupViewController:call("getCurrentPopupView")
		if curView then
			local newPos = curView:convertToNodeSpace(cc.p(x, y))

            -------- 弹窗根节点 -------
            self.infoView = cc.Node:create()
            self.infoView:setPosition(newPos)
            curView:addChild(self.infoView)

            -------- 背景图 -------
            local showColorBg = CCLoadSprite:call("createScale9Sprite", "06.png")
            showColorBg:setContentSize(cc.size(300, 100))
            showColorBg:setAnchorPoint(cc.p(0.5,0))
            showColorBg:setPosition(cc.p(0,0))
            self.infoView:addChild( showColorBg )

            -------- 建筑名称 -------
            local nameLabel = cc.Label:createWithSystemFont(name, "Helvetica", 20, cc.size(0.0,0))
            nameLabel:setColor(cc.c3b(142, 133, 101))
            nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
            nameLabel:setPosition(0, 75)
            self.infoView:addChild(nameLabel)

            -------- 守军数量 -------
            local armyLabel = cc.Label:createWithSystemFont(armyNum, "Helvetica", 20, cc.size(0.0,0))
            armyLabel:setColor(cc.c3b(142, 133, 101))
            armyLabel:setAnchorPoint(cc.p(0, 0.5))
            armyLabel:setPosition(-120, 25)
            self.infoView:addChild(armyLabel)

            -------- 角色名称 -------
            local juseLabel = cc.Label:createWithSystemFont(getLang(juse), "Helvetica", 20, cc.size(0.0,0))
            juseLabel:setColor(juseColor)
            juseLabel:setAnchorPoint(cc.p(1, 0.5))
            juseLabel:setPosition(120, 25)
            juseLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_RIGHT)
            self.infoView:addChild(juseLabel)
        end

        return true
    end
    return false
end

--[[********************************************************************************************
* onTouchEnded -- 触摸移动或抬起时，关闭信息弹窗                                                   *
*                                                                                             *
*=============================================================================================]]
function DBTerritorialWarBuildingResetCell:onTouchEnded()
    if self.infoView ~= nil then 
        self.infoView:removeFromParent()
        self.infoView = nil
    end
end

--[[********************************************************************************************
* onGotoMapClick -- 根据当前建筑坐标，跳转到对应地图上的位置                                          *
*                   该功能废弃，改为弹出信息弹窗                                                    *
*                                                                                             *
*=============================================================================================]]
function DBTerritorialWarBuildingResetCell:onGotoMapClick()
    -- Dprint("跳转到"..self.data.x..":"..self.data.y)
    PopupViewController:call("removeAllPopupView")
    local point = WorldController:call("getPointByIndex", atoi(self.data.pointId))
    WorldMapView:call("gotoTilePoint", point)    
end

--[[********************************************************************************************
* onResetClick -- 重置操作                                                                      *
*                                                                                             *
*=============================================================================================]]
function DBTerritorialWarBuildingResetCell:onResetClick()
    DBTerritorialWarController.getInstance():getNoticeCenter():trigger("DBTerritorialWarBuildingResetCell", self.data.buildingId)
end

return DBTerritorialWarBuildingResetCell