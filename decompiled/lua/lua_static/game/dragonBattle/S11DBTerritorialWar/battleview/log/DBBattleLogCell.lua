--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                        战斗日志面板 cell                                      *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBBattleLogCell = class("DBBattleLogCell", function ()
	return cc.Layer:create()
end)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBBattleLogCell:create()
	local view = DBBattleLogCell.new()
	Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.log.DBBattleLogCell_ui"):create(view, 0)
	view:initView()
	return view
end

 --[[********************************************************************************************
 * initView -- 初始化视图，太耐交互事件                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBBattleLogCell:initView()
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
			self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self.ui.touchLayer:registerScriptTouchHandler(touchHandle)
    self.ui.touchLayer:setTouchEnabled(true)
    self.ui.touchLayer:setSwallowsTouches(false)
end

 --[[********************************************************************************************
 * refreshCell -- 刷新                                                                          *
 *                                                                                             *
 *                   aid         string  联盟ID，空表示系统推送消息，有联盟ID，联盟ID相等表示己方      *
 *                   lang        string  己方多语言ID                                           *
 *                   enemyLang   string  敌方多语言ID                                           *
 *                   buildingId  string  建筑ID                                                *
 *                   x           int     建筑x                                                 *
 *                   y           int     建筑y                                                 *
 *                   params      扩展参数 array string类型                                       *
 *                                                                                             *
 *=============================================================================================]]
function DBBattleLogCell:refreshCell(info, idx)
    self.data = info

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local allianceId = playerInfo:call("getAllianceId")
	if info.aid == "" then 
		self.ui.m_label:setColor( cc.c3b(255, 255, 255) )
	elseif info.aid == allianceId then 
		self.ui.m_label:setColor( cc.c3b(0, 230, 255) )
	else
		self.ui.m_label:setColor( cc.c3b(255, 87, 94) )
	end

	local buildName = ""
	local config    = DBTerritorialWarController.getInstance():getBuildingConfig( info.buildingId )
	if config then 
		buildName = getLang(config.name) .. " (" .. info.x .. "," .. info.y .. ")"
	end

	if info.aid ~= allianceId then 
		if #info.params == 0 then 
			self.ui.m_label:setString(getLang(info.enemyLang, buildName))
		else
			self.ui.m_label:setString(getLang(info.enemyLang, buildName, info.params[1]))
		end
	else
		if #info.params == 0 then 
			self.ui.m_label:setString(getLang(info.lang, buildName))
		else
			self.ui.m_label:setString(getLang(info.lang, buildName, info.params[1]))
		end
	end
end

 --[[********************************************************************************************
 * onTouchBegan -- 按钮点击                                                                     *
 *                                                                                             *
 *=============================================================================================]]
function DBBattleLogCell:onTouchBegan(x, y)
	if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD 
					and PlayerInfoController:getServerType() == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR 
					and self.data ~= nil and touchInside(self.ui.touchLayer, x, y) then 
		self.touchPoint = ccp(x, y)
		return true
	end
    return false
end

function DBBattleLogCell:onTouchMoved(x, y)

end

function DBBattleLogCell:onTouchEnded(x, y)
	if touchInside(self.ui.touchLayer, x, y) and ccpDistance(self.touchPoint, ccp(x, y)) < 10 then
		self:onGotoClick()
	end
end

 --[[********************************************************************************************
 * onGotoClick -- 按钮点击，跳转到大地图对应建筑位置                                                 *
 *                                                                                             *
 *=============================================================================================]]
function DBBattleLogCell:onGotoClick()
	if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD 
					and PlayerInfoController:getServerType() == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR 
					and self.data ~= nil then 
		local config = DBTerritorialWarController.getInstance():getBuildingConfig( self.data.buildingId )
		if not config or (config and config.type == WorldCityType.DB_TERRITORIAL_WAR_CARRIAGE_POINT) then 
			return
		end
		local currentServerId = GlobalData:call("getPlayerInfo"):getProperty("currentServerId")
		WorldMapView:call("instance"):call("gotoTilePoint", ccp(tonumber(self.data.x), tonumber(self.data.y)), currentServerId)
	end
end

return DBBattleLogCell