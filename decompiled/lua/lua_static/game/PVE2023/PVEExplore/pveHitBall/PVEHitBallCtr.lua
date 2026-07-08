----------------
---欢乐碎碎求ctr
----------------

local PVEHitBallCtr = class("PVEHitBallCtr")

local   PVEHitBallCtrInstance = nil

local PVEHitBallCtrInstance = PVEHitBallCtrInstance or nil
function PVEHitBallCtr.getInstance()
	if PVEHitBallCtrInstance == nil then
		PVEHitBallCtrInstance = PVEHitBallCtr.new()
	end
	return PVEHitBallCtrInstance
end
function PVEHitBallCtr:getResKey()
    return "PVEHitBall"
end
function PVEHitBallCtr:ctor()
 
end

function PVEHitBallCtr:openMainView(eventData)
   
    self:initConfig()
    local view = Drequire("game.PVE2023.PVEExplore.pveHitBall.PVEHitBallMainView"):create(self,eventData)
    PopupViewController:addPopupView(view)
end
function PVEHitBallCtr:initConfig( ... )
    local config = self:getConfig()
    if not self.ballsConfig then
        self.ballsConfig = {}
        self.ballIds = {}
        local para2 =  config.k1
        --para2 =  "9940773001,HappyHitBall_ball1.png;9940773002,HappyHitBall_ball2.png;9940773003,HappyHitBall_ball3.png;9940773004,HappyHitBall_ball4.png"
        local ballstr = string.split(para2,";")
        for i, v in ipairs(ballstr) do
            local temp = string.split(v,",")
            local data = {pic = temp[2],score = tonumber(temp[3]) or 1}
            self.ballsConfig[temp[1]] = data
            table.insert(self.ballIds,temp[1])
        end
    end
   
end
function PVEHitBallCtr:addSpine(jsonName,aniName,parent)
    local Utils = Drequire('game.formationTrain.utils.Utils')
    local ani = Utils.createSpine( jsonName,aniName)
    if ani then
        parent:addChild(ani)
    end
    return ani
end
function PVEHitBallCtr:getConfig()
    if not self.config then
        local  PVEMapCtl =  require("game.PVE2023.PVEMapCtl").getInstance()
        self.config = PVEMapCtl:getPVEConfig():getSettingConfig("happy_hit_ball")
    end
    return self.config
end
--游戏结束
function PVEHitBallCtr:reqFinish(param)
    local score = 0
    for key, value in pairs(param) do
       score = score + value.num *  self.ballsConfig[key].score 
    end
    local PVEExploreCtl = require("game.PVE2023.PVEExplore.PVEExploreCtl").getInstance()
    PVEExploreCtl:reqExploreFinish(1,score,function (tbl)
        self:parseEndData(tbl)
    end)
  

end
function PVEHitBallCtr:parseEndData(tbl)
        --dump(tbl,"PVEHitBallCtr---reqPay-",10)
        if tbl.rewardArr then
            self.results = tbl
          
            CCSafeNotificationCenter:postNotification("PVEHitBallEndView_refresh")
            
        end
end

return PVEHitBallCtr