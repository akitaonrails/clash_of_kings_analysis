
---- 主要管理 战场上行军队列UI 展示  点击相应 切换战场相应的聚合控制器（押镖，矿车 ，女神）
local SkyBattlefieldMarchController = class("SkyBattlefieldMarchController")
local _SKYMarchInstance = nil

function SkyBattlefieldMarchController.getInstance()
    if not _SKYMarchInstance then
        _SKYMarchInstance = SkyBattlefieldMarchController.new()
    end

    return _SKYMarchInstance
end

function SkyBattlefieldMarchController:ctor()
 
    --监听消息
    registerScriptObserver(self, self.createQueueUI, "SKY_BASEQUEUE_UI")
    registerScriptObserver(self, self.accelerate, "SKY_COMMERCIAL_ACCELERATE")
    registerScriptObserver(self, self.removeOthers, "SKY_COMMERCIAL_PURGE")
    registerScriptObserver(self, self.clearAllMarch, "SKY_COMMERCIAL_CLEAR")
    registerScriptObserver(self, self.clickMap, "SKY_COMMERCIAL_CLICKMAP")
    registerScriptObserver(self, self.addCamelRoad, "SKY_COMMERCIAL_ROAD")
    registerScriptObserver(self, self.unlockMorale, "SKY_COMMERCIAL_MORALE")
    self.queueCount = 0
    self.tmpHeight = 0
    
end
function SkyBattlefieldMarchController:accelerate(param)
    SBFEController.getInstance():accelerate(param)
    SBFMController.getInstance():accelerate(param)
end 

function SkyBattlefieldMarchController:syncQueueData()

    local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
    
    if skyController:isSkyBattlefield() then 
        SBFEController.getInstance():syncQueueData()
        SBFMController.getInstance():syncQueueData()
    end 
   
end 
--队列显示在主UI
function SkyBattlefieldMarchController:createQueueUI(recipient)
    
    if  recipient  then 
        self.queueCount = 0
        self.tmpHeight = 0
        SBFEController.getInstance():createQueueUI(recipient)
        SBFMController.getInstance():createQueueUI(recipient)
        recipient:setObject(CCString:create(tostring(self.queueCount)), "queueCount")
    end 
  
end

--删除不是自己类型的行军信息
function SkyBattlefieldMarchController:removeOthers()
    SBFEController.getInstance():removeOthers()
    SBFMController.getInstance():removeOthers()
end

--移除所有队列
function SkyBattlefieldMarchController:clearAllMarch()
    SBFEController.getInstance():clearAllMarch()
    SBFMController.getInstance():clearAllMarch()
end

--地图点击判断是否点到队列
function SkyBattlefieldMarchController:clickMap(param)
    SBFEController.getInstance():clickMap(param)
    SBFMController.getInstance():clickMap(param)
end





--地图镖车线路
function SkyBattlefieldMarchController:addCamelRoad()
    SBFEController.getInstance():addCamelRoad()
  --  SBFMController.getInstance():addCamelRoad()
end


--解锁士气提示
function SkyBattlefieldMarchController:unlockMorale(param)
    SBFEController.getInstance():unlockMorale(param)
   -- SBFMController.getInstance():unlockMorale(param)
end


function SkyBattlefieldMarchController:purge()
    unregisterScriptObserver(self, "SKY_BASEQUEUE_UI")
    unregisterScriptObserver(self, "SKY_COMMERCIAL_ACCELERATE")
    unregisterScriptObserver(self, "SKY_COMMERCIAL_PURGE")
    unregisterScriptObserver(self, "SKY_COMMERCIAL_CLEAR")
    unregisterScriptObserver(self, "SKY_COMMERCIAL_CLICKMAP")
    unregisterScriptObserver(self, "SKY_COMMERCIAL_ROAD")
    unregisterScriptObserver(self, "SKY_COMMERCIAL_MORALE")
    
    SBFEController.getInstance():purge()
    SBFMController.getInstance():purge()

    _SKYMarchInstance = nil
end

return SkyBattlefieldMarchController
