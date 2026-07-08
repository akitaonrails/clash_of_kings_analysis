--小球游戏 数据处理
local BallGameFunc = require("game.BallGame.BallGameFunc")
local PVEBallGameCtl = class("PVEBallGameCtl")
local _PVEBallGameIns = nil
function PVEBallGameCtl.getInstance()
    if  _PVEBallGameIns == nil then
        _PVEBallGameIns = PVEBallGameCtl.new()
    end
    return _PVEBallGameIns
end


function PVEBallGameCtl:ctor()
   self.curLevel = ""--当前关卡
   
end
function PVEBallGameCtl:openMainView(eventData)
    self.curLevel = eventData.configId
    local view = Drequire("game.PVE2023.PVEExplore.pveBallGame.PVEBallGameMainView"):create(self,eventData)
    PopupViewController:addPopupView(view)
end
function PVEBallGameCtl:reqReward(id)
    utils.requestServer( 'ball_game.reward', 
        {{"id",CCString:create(id)}}, nil, function ( tbl )
        if not table.isNilOrEmpty(tbl.rewardArr) then
            createTableFlyReward(tbl.rewardArr)
        end 
       
    end ,nil)
end
function PVEBallGameCtl:getGameConfig()
    if not self.gameConfig then
        local param = {ball_game_level = "luaxml_pve_ball_game_level",ball_main = "pve_ball_main"}
        self.gameConfig = require("game.BallGame.BallGameConfig"):create(param)
    end
    return  self.gameConfig
end

function PVEBallGameCtl:checkOpen()
    if DynamicResourceController2:call("checkDynamicResource", "BallGame_face") == false then return false end
    return false
end



function PVEBallGameCtl:purge()
    _PVEBallGameIns = nil
end
return PVEBallGameCtl
