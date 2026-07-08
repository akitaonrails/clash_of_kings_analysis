--小球游戏 数据处理
local BallGameFunc = require("game.BallGame.BallGameFunc")
local SmallBallGameCtl = class("SmallBallGameCtl")
local _BallGameInstance = nil
function SmallBallGameCtl.getInstance()
    if  _BallGameInstance == nil then
        _BallGameInstance = SmallBallGameCtl.new()
    end
    return _BallGameInstance
end
local LOCAL_HIDE_BTN = "BALL_GAME_HIDE_BTN" 

function SmallBallGameCtl:ctor()
   
   self.isReward = false --当前关卡是否已领过奖励
   self.ishasSmallGame = false
   
   self.curLevelArray = {}
   self.curIndex = 1
  
end

function SmallBallGameCtl:getNextCurId()
    local  nextid =   self.curIndex + 1
    if nextid <= #self.curLevelArray then 
        self.curIndex = nextid
        return  self.curLevelArray[nextid]
    end 
    return nil 
end 

function SmallBallGameCtl:getGameConfig()
    if not self.gameConfig then
        self.gameConfig = require("game.SmallGame.BallGame.SmallBallGameConfig"):create()
    end
    return  self.gameConfig
end

--选项保存到本地
function SmallBallGameCtl:setLocalRecord(is)
    -- local key = LOCAL_HIDE_BTN..PlayerInfoController:getUid()
    -- local value = cc.UserDefault:getInstance():getBoolForKey(key, false)  
    -- if value ~= is then
    --     cc.UserDefault:getInstance():setBoolForKey(key, is) 
    --     if is then
    --        self:tryDestroyIcon()
    --     else
    --        self:tryCreateIcon()
    --     end
    -- end
end
function SmallBallGameCtl:getLocalRecord()
    -- local key = LOCAL_HIDE_BTN..PlayerInfoController:getUid()  
    -- return cc.UserDefault:getInstance():getBoolForKey(key, false)
end

--日常入口---------------------------------------
--功能入口是否开启

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function SmallBallGameCtl:getTipsCount()
    return  0
end
  
-- 必须实现的函数，创建对应页面
function SmallBallGameCtl:createView(levelArry)
    
    local  arr = string.split(levelArry,"-")
    self.curLevelArray =  arr or {"52458722","52458723","52458724"}
    self.curLevel =  self.curLevelArray[1]
    LogController:sendBiEvent("new_user_process_order", {flag = "index_6_start"})
    SceneController:call("gotoScene", SCENE_ID_SMALLGAME)
    local view = Drequire("game.SmallGame.BallGame.SmallBallGameView"):create()
    PopupViewController:addPopupInView(view)
end
  
-- 必须实现的函数
function SmallBallGameCtl:getObjName()
   return getLang("52396221")
end
  


function SmallBallGameCtl:purge()
   _BallGameInstance = nil
end
return SmallBallGameCtl
