--[[ 
	世界杯boss战报界面
    @author: Awen
    @date: 2022-04-08
 ]]
local MailWorldCupBossView = class("MailWorldCupBossView", function() return PopupBaseView:create() end)
local json = require("CommonLib.dkjson")

function MailWorldCupBossView.create(mailInfo)
    local view = MailWorldCupBossView.new()
    Drequire("game.Mail.MailWorldCupBossView_ui"):create(view, 5)
    if view:initView(mailInfo) then
        return view
    end
end
 
function MailWorldCupBossView:initView(mailInfo)
    if mailInfo == nil then
        return false
    end
    registerTouchHandler(self)
	self:setTouchEnabled(true)
    CCLoadSprite:call("doResourceByCommonIndex", 6, true)
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
    self:call("setMailUuid", mailInfo:getProperty("uid"))

    local t = mailInfo:getProperty("createTime") / 1000
    self.ui.m_labelTime:setString(os.date("%Y-%m-%d %H:%M:%S",t))

    local content = mailInfo:getProperty("contents")
    local jsonObj = json.decode(content)
    if jsonObj == nil then
        return false
    end
    local bossInfo = jsonObj.bossInfo
    if bossInfo == nil then
        return false
    end
    dump(jsonObj, 'MailWorldCupBossView:jsonObj', 10)

    -- boss信息
    self.ui.m_nodeHead:removeAllChildren()
    local headStr = CCCommonUtilsForLua:call("getPropByIdGroup","worldboss",tostring(bossInfo.id),"monster_update")
    headStr = headStr .. ".png"
    local bossFrame = CCLoadSprite:call("getSF", headStr)
    if bossFrame == nil then
        headStr = "mailboss.png"
    end
    local bossSpr = CCLoadSprite:createSprite(headStr)
    CCCommonUtilsForLua:call('setSpriteMaxSize', bossSpr, 100)
    self.ui.m_nodeHead:addChild(bossSpr)
    -- 名称
    local nameStr = CCCommonUtilsForLua:call("getPropByIdGroup","worldboss",tostring(bossInfo.id),"name")
    self.ui.m_labelName:setString(getLang(nameStr))
    -- 坐标
    self.bossPosIndex = atoi(bossInfo.point)
    local mapType = WorldController:call("getMapTypeByServerType", mailInfo:getProperty("serverType"))
    self.bossPosPoint = WorldController:call("getPointByMapTypeAndIndex", self.bossPosIndex, mapType)
    self.ui.m_labelPos:setString(getLang("105521", self.bossPosPoint.x, self.bossPosPoint.y))	--105521=X：{0} Y：{1}
    self.ui.m_sprUnderLine:setPreferredSize(cc.size(self.ui.m_labelPos:getContentSize().width, 1))
    -- 血量
    local cur = atoi(bossInfo.hp)
    local max = atoi(bossInfo.maxhp)
    local process = math.max(cur / max, 0)
    process = math.min(process, 1)
    self.ui.m_sprProcess:setScaleX(process)
    self.ui.m_labelProcess:setString(string.format("%d%%", process * 100))
    
    if jsonObj.attackHp > 0 then
        jsonObj.attackHp = -jsonObj.attackHp
    end
    self.ui.m_labelHp:setString(tostring(jsonObj.attackHp))
    
    -- 成员
    if table.isNilOrEmpty(jsonObj.userMarchInfo) == false then
        self.ui:setTableViewDataSource("m_tableView", jsonObj.userMarchInfo)
    end

    -- 信息
    self.ui.m_labelInfo1:setString(tostring(jsonObj.marchNum))
    self.ui.m_labelInfo2:setString(CC_CMDITOA(atoi(jsonObj.soldierNum)))
    self.ui.m_labelInfo3:setString(CC_CMDITOA(atoi(jsonObj.score)))

    return true
end

-- 点击关闭
function MailWorldCupBossView:onClickBtnClose()
    PopupViewController:call("goBackPopupView")
end

function MailWorldCupBossView:onTouchBegan(x, y)
    return isTouchInsideVis(self.ui.m_nodePos, x, y)
end

function MailWorldCupBossView:onTouchMoved(x, y)
end

function MailWorldCupBossView:onTouchEnded(x, y)
    if isTouchInsideVis(self.ui.m_nodePos, x, y) then
        PopupViewController:call("forceClearAll", true)

        WorldController:call("getInstance"):setProperty("openTargetIndex", self.bossPosIndex)
        local sceneId = SceneController:call("getCurrentSceneId")
        local scene = WorldMapView:call("instance")
        if sceneId == SCENE_ID_WORLD and scene ~= nil then
            scene:call("gotoTilePoint", self.bossPosPoint)
        else
            SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, self.bossPosIndex)
        end
    end
end

return MailWorldCupBossView