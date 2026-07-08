--英雄BP，宠物BP 配置
local HeroBPConfig = class("HeroBPConfig")
local configContent ={
	{--英雄Bp
		res = "HeroBP_face,HeroBP2_face",
		funOpen = "general_bp",
		rewardProto = "generalBP.reward",
		uiProto = "generalBP.data",
		cellCCBI = "HeroBPTaskCell",
		uiCCBI = "HeroBPView",
		iconName = "HeroBPView_03",
		upFuncName = "changeBG",
		jumpFunc = "jumpHero",
		xmlName = "general_base",
		funOpenAllReward = "one_key_general_bp_open", -- 开关一键领取
    },
	{--魔宠bp
		res = "HeroBP_face,NightCity_face,NightPet_face",
		funOpen = "magic_pet_bp",
    	rewardProto = "magicPetBP.reward",
		uiProto = "magicPetBP.data",
        cellCCBI = "PetBPTaskCell",
		uiCCBI = "PetBPView",
		iconName = "mochongchengzhang_icon",
		upFuncName = "changePet",
		jumpFunc = "jumpPet",
		xmlName = "night_pet"
	},
	{--英雄bp复刻
		res = "HeroBP_face,HeroBP2_face",
		funOpen = "general_bp",
		rewardProto = "generalBP.reward",
		uiProto = "generalBP.data",
		cellCCBI = "HeroBPTaskCell",
		uiCCBI = "HeroBPView",
		iconName = "HeroBPView_03",
		upFuncName = "changeBG",
		jumpFunc = "jumpHero",
		xmlName = "general_base",
		funOpenAllReward = "one_key_another_general_bp_open",
	},
}
local config = {
	["57607"] = configContent[1],
    ["57652"] = configContent[2],
	["57678"] = configContent[3],
}
function HeroBPConfig:getConfig( actId )
	if  config[actId] then
		return config[actId]
	end
end
function HeroBPConfig:loadRes(actId)
	if  config[actId] then
		local res = config[actId].res
		for i,resName in ipairs(string.split(res,",")) do
			CCLoadSprite:call("loadDynamicResourceByName", resName or "HeroBP_face")
		end
	end 
end
--获得标题
function HeroBPConfig:getTitleName( actId ,id)
	if  config[actId] and config[actId].xmlName then
		return CCCommonUtilsForLua:getPropByIdGroup(config[actId].xmlName,id, "name")
	end
	return ""
end
return HeroBPConfig
