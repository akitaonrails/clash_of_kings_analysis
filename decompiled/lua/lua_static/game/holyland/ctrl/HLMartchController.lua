HLMartchController = class("HLMart c hController")

local _instance = nil

HLMartchController.ARMY_STATE = {
    NONE = 0, --无状态
    MARCH = 1,--出征
    HELP = 2,--援助
    PENDING = 3,--托管
    HEALING = 4,--恢复
    FIGHT_WAIT= 5,--战斗等待
    FIGHT = 6 ,--战斗
}

local  HLCmd = HolyLandController:getInstance():getCmdManager()
function HLMartchController.getInstance()
    if _instance == nil then
        _instance = HLMartchController.new();
        _instance:init()
    end
    return _instance;
end

function HLMartchController.purge()
	_instance = nil
end

function HLMartchController:init()
   self.mSanctuaryArmys = {} 
   self.m_mainStage = NB_BATTLE_STAGE.NB_STAGE_FIGHT          -- 主阶段
   self.m_subStage = NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_WAGEWAR -- 子阶段
end


return HLMartchController