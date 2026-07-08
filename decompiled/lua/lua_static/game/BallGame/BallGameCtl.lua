--小球游戏 数据处理
local BallGameFunc = require("game.BallGame.BallGameFunc")
local BallGameCtl = class("BallGameCtl")
local _BallGameInstance = nil
function BallGameCtl.getInstance()
    if  _BallGameInstance == nil then
        _BallGameInstance = BallGameCtl.new()
    end
    return _BallGameInstance
end
local LOCAL_HIDE_BTN = "BALL_GAME_HIDE_BTN" 

function BallGameCtl:ctor()
   self.curLevel = 1--当前关卡
   self.isReward = false --当前关卡是否已领过奖励
end
function BallGameCtl:reqData(callBack)
    utils.requestServer( 'ball_game.ui', 
        {}, nil, function ( tbl )
        self:parseData(tbl)
  
    end ,nil)
end
function BallGameCtl:parseData(tbl)
    if tbl.id then
       self.curLevel = tbl.id
    end
    if tbl.hasReward then
       self.isReward =  tbl.hasReward == "1"
    end
    CCSafeNotificationCenter:postNotification("MSG_BALL_GAME_REFRESH")
end
function BallGameCtl:reqReward(id)
    utils.requestServer( 'ball_game.reward', 
        {{"id",CCString:create(id)}}, nil, function ( tbl )
        if not table.isNilOrEmpty(tbl.rewardArr) then
            createTableFlyReward(tbl.rewardArr)
        end 
       
    end ,nil)
end
function BallGameCtl:getGameConfig()
    if not self.gameConfig then
        self.gameConfig = require("game.BallGame.BallGameConfig"):create()
    end
    return  self.gameConfig
end

--选项保存到本地
function BallGameCtl:setLocalRecord(is)
    local key = LOCAL_HIDE_BTN..PlayerInfoController:getUid()
    local value = cc.UserDefault:getInstance():getBoolForKey(key, false)  
    if value ~= is then
        cc.UserDefault:getInstance():setBoolForKey(key, is) 
        if is then
           self:tryDestroyIcon()
        else
           self:tryCreateIcon()
        end
    end
end
function BallGameCtl:getLocalRecord()
    local key = LOCAL_HIDE_BTN..PlayerInfoController:getUid()  
    return cc.UserDefault:getInstance():getBoolForKey(key, false)
end
function BallGameCtl:checkIcon()
    if self:checkOpen()  and  not self:getLocalRecord() then
      self:tryCreateIcon()
    end
end
--创建按钮
function BallGameCtl:getIconConfig()
    return { iconName = "game.BallGame.BallGameIcon", iconType = 6, order = 1 }
end

function BallGameCtl:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function BallGameCtl:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end

--日常入口---------------------------------------
--功能入口是否开启
--开关开启&&某个建筑达到多少等级
function BallGameCtl:checkOpen()
    --return true
    if isCrossServerNow() then return false end
    if not CCCommonUtilsForLua:isFunOpenByKey("guide_ball")  then return false end
    if DynamicResourceController2:call("checkDynamicResource", "BallGame_face") == false then return false end
    local lv = CCCommonUtilsForLua:getPropByIdGroup("data_config","guide_ball","k2")
    local buildKey = CCCommonUtilsForLua:getPropByIdGroup("data_config","guide_ball","k1")
    if buildKey ~= "" and lv ~= "" then
        local buildLV = BallGameFunc:getBuildLevel(buildKey)
        local lv = tonumber(lv)
        return buildLV >= lv
    end
    return false
end
-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function BallGameCtl:getTipsCount()
    return  0
end
  
-- 必须实现的函数，创建对应页面
function BallGameCtl:createView(viewSize)
    local view = Drequire("game.BallGame.BallGameMainView"):create(viewSize)
    return view
end
  
-- 必须实现的函数
function BallGameCtl:getObjName()
   return getLang("52396221")
end
  
-- 必须实现的函数
function BallGameCtl:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "BallGame_face")
    local pic = "ball_game_icon.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return tpic
end


function BallGameCtl:purge()
   _BallGameInstance = nil
end
return BallGameCtl
