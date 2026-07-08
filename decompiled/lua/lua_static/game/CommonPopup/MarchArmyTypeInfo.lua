local CCLoadSprite = CCLoadSprite
local pairs = pairs
local string = string
local tonumber = tonumber


local MarchArmyTypeInfo = class("MarchArmyTypeInfo", function() return cc.Layer:create() end )

function MarchArmyTypeInfo:create(color)
	local view = MarchArmyTypeInfo.new()
	Drequire("game.CommonPopup.MarchArmyTypeInfo_ui"):create(view, 1)
    view:initView(color)
	return view
end


function MarchArmyTypeInfo:initView(color)
    
    

    local type = {1,3,5,7}
    for i = 1, 4 do
        local _type  = type[i]
        local armPic = string.format("Icon_army_type%s.png", _type)
        local _iconFrame =  CCLoadSprite:call("getSF", armPic)
        if _iconFrame then
            self.ui["icon"..i]:setSpriteFrame(_iconFrame)
	    end        
        self.ui["m_value"..i]:setString("25%")

        if color then 
             self.ui["m_value"..i]:setColor(color)
        end
    end    
    return true;
end

function MarchArmyTypeInfo:refresh(map)
    local battleInfos = map or TroopsController:call("getInstance"):getProperty("m_tmpBattleInfos")
    self:setRateBySoldiers(battleInfos,map ~= nil )
end

function MarchArmyTypeInfo:setRateBySoldiers(battleInfos,isRound)
     -- 各种兵种总数
     local armyTypes = {0, 0, 0, 0};
     local total = 0

     for key, value in pairs(battleInfos) do
         if (value > 0 and key ~= self.m_soldierId) then
             total = total + value
             
             local arm = CCCommonUtilsForLua:getPropById(key, "arm");
             local armType = tonumber(arm)
             -- 步兵
             if (armType == ArmEnumType.ARM_BU or armType == ArmEnumType.ARM_QIANG) then
                 armyTypes[1] = armyTypes[1] + value
             end
             
             -- 骑兵
             if (armType == ArmEnumType.ARM_RIDE or armType == ArmEnumType.ARM_RIDE_SHE) then
                 armyTypes[2] = armyTypes[2] + value
             end
             
             -- 弓兵
             if (armType == ArmEnumType.ARM_GONG or armType == ArmEnumType.ARM_NU) then
                armyTypes[3] = armyTypes[3] + value
             end
 
             -- 车兵
             if (armType == ArmEnumType.ARM_TOU_SHI_BING or armType == ArmEnumType.ARM_CHE) then
                 armyTypes[4] = armyTypes[4] + value
             end
         end
     end

     for i = 1, 4 do   
        local per = 0
        if total > 0 then 
            per = armyTypes[i] / total * 100
            if isRound then
                per = math.floor(per + 0.5)
            else 
                per = math.floor(per)
            end
            
        end
        self.ui["m_value"..i]:setString(per .. "%")
    end    

end


return MarchArmyTypeInfo