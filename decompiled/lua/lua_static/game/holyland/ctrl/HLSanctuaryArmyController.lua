HLSanctuaryArmyController = class("HLSanctuaryArmyController")

local _instance = nil

HLSanctuaryArmyController.ARMY_STATE = {
    NONE = 0, --无状态
    MARCH = 1,--出征
    HELP = 2,--援助
    PENDING = 3,--托管
    HEALING = 4,--恢复
    FIGHT_WAIT= 5,--战斗等待
    FIGHT = 6 ,--战斗
}

local  HLCmd = HolyLandController:getInstance():getCmdManager()
function HLSanctuaryArmyController.getInstance()
    if _instance == nil then
        _instance = HLSanctuaryArmyController.new();
        _instance:init()
    end
    return _instance;
end

function HLSanctuaryArmyController.purge()
	_instance = nil
end

function HLSanctuaryArmyController:init()
   self.mSanctuaryArmys = {} 
   self.mArmyNums = 0
   self.mArmyNumMax = 3
   self.mArmyIndex = 1 --默认为1
end

function HLSanctuaryArmyController:getConfigModel()
    -- pet config
    return self.m_holyLandConfigModle
end


function HLSanctuaryArmyController:isAramysMax()
    return self.mArmyNums >=  self.mArmyNumMax
end 

function HLSanctuaryArmyController:updateSanctuaryArmy(data)
    self.mSanctuaryArmys = {}
    self.mArmyNums = #data.armyInfo
    HolyLandController:getInstance():setSelfQueueData(data.armyInfo)
end 

function HLSanctuaryArmyController:requsetSanctuaryArmy()
   
end 

function HLSanctuaryArmyController:requsetPowerCmd(index,petDragonUid,generalId,powers,battleBookUuid)
    local pramrs = {
      
        index = CCInteger:create(index),
        petDragonUid = petDragonUid,
        generalId = generalId,
        power = CCInteger:create(powers),
        battleBookUuid = battleBookUuid,
       
    }
    HLCmd:requestServer("sanctuaryArmy.power",pramrs,function(cmd,data,dict)
        if data.errorCode then
            CCCommonUtilsForLua:call("flyText", data.errorCode)
            return
        end
        
        CCSafeNotificationCenter:postNotification("sanctuaryArmy.power", dict)
        end 
    )
end 

function HLSanctuaryArmyController:requsetSaveArmy(index,petDragonUid,generalId,armys,battleBookUuid,power)
    local pramrs = {
      
        index = CCInteger:create(index),
        petDragonUid = petDragonUid,
        generalId = generalId,
        soldiers = armys,
        power = CCLong:create(power),
        battleBookUuid = battleBookUuid,
       
    }
    HLCmd:requestServer("sanctuaryArmy.save",pramrs,function(cmd,data)
        if data.errorCode then
            CCCommonUtilsForLua:call("flyText", data.errorCode)
            return
        end
        CCCommonUtilsForLua:call("flyHint", "", "", "保存成功")
        self:requsetSanctuaryArmy()
        end 
    )
end 


function HLSanctuaryArmyController:loadRes()
    -- 加载资源
    CCLoadSprite:call("loadDynamicResourceByName", "NightCity_face")
end


return HLSanctuaryArmyController