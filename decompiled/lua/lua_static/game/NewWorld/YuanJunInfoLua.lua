local YuanJunInfoLua = class("YuanJunInfoLua")

function YuanJunInfoLua:ctor()
    -- self:parseInfo(data)
    return self
end
function YuanJunInfoLua:getName(data)
    if data.name then 
        return  data.name
    end 

    if  data.ownerInfo then 
        return data.ownerInfo.name or ""
    end 

    return ""
end 
function YuanJunInfoLua:parseInfo(data)
	self.m_data = data

    self.m_isLeader = false;
    self.m_canUse = true;
    self.m_uid = data.uid or ""
    self.m_uuid = data.uuid or ""
    self.m_allianceId = data.allianceId or ""
    self.m_ownerInfo = data.ownerInfo
    self.m_name =  self:getName(data)
    

    self.m_pic = ""
    if data.pic then
        self.m_pic =  data.pic 
        if shouldForceChangePic(pic) then 
            self.m_pic = "g044" 
        end
    elseif  self.m_ownerInfo and self.m_ownerInfo.pic then 
    
            self.m_pic = self.m_ownerInfo.pic
            if shouldForceChangePic(pic) then 
                self.m_pic = "g044" 
            end
    end
     
    if  data.picVer then 
        self.m_picVer = tonumber(data.picVer or "0")
    elseif  self.m_ownerInfo and self.m_ownerInfo.picVer then 
        self.m_picVer = tonumber(self.m_ownerInfo.picVer or 0)
    end 
    
    self.m_picfraId = ""
    if data.picfraId and data.picfraId ~= "" then 
        self.m_picfraId = data.picfraId or ""
    elseif self.m_ownerInfo and self.m_ownerInfo.m_picfraId and self.m_ownerInfo.m_picfraId ~= "" then 
        self.m_picfraId  = self.m_ownerInfo.m_picfraId
    end 

   

    self.m_power = tonumber(data.power or "0")
    self.m_num = tonumber(data.totalTroops or "0")

    if data.arrivalTime then
        self.m_arrivalTime = GlobalDataCtr.changeTime(tonumber(data.arrivalTime) / 1000 or 0)
    end
    if data.startTime then
        self.m_startTime = GlobalDataCtr.changeTime(tonumber(data.startTime) / 1000 or 0)
    end

    self.m_state = tonumber(data.state or "0")
    self.m_raceType = tonumber(data.raceType or "-1")
    self.m_soldiers = data.soldiers or {}
    self.m_generals = data.generals or {}
    if self.m_pic == "" or self.m_pic == "0" then
        self.m_pic  = "g044"
    end

    self.m_dragon = data.petDragon
    
    self.m_NewGenerals = data.newGeneral  

    self.m_shelter = (data.shelter or "") == "1"

    if data.dragonBattleBuildingDetail then
        local detailData = data.dragonBattleBuildingDetail
        self.m_stageLock = detailData.stageLock == "1"
        self.m_fixEndTime = GlobalDataCtr.changeTime(tonumber(detailData.fixEndTime) / 1000 or 0)
    end
   
    self.m_open = false
    self.m_index = 0
end

return YuanJunInfoLua