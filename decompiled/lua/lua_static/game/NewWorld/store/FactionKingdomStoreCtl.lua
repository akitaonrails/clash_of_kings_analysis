local FactionKingdomStoreCtl = class("FactionKingdomStoreCtl")


local storeInstance = storeInstance or nil
function FactionKingdomStoreCtl.getInstance()
	if storeInstance == nil then
		storeInstance = FactionKingdomStoreCtl.new()
	end
	return storeInstance
end


function FactionKingdomStoreCtl:ctor()
	self.storeId = "136"
    self.sciceneData = {}
end

function FactionKingdomStoreCtl:repStoreData(callBack1)
    -- body
    local function callBack(tbl)
        -- body

        self.mallData =  tbl
        if callBack1 then
            -- body
            callBack1(tbl)
        end
    end
    utils.requestServer('mall.data', {{"mallId", CCString:create(self.storeId)}}, nil,callBack)
end

function FactionKingdomStoreCtl:storeBuy(targetId,num,callBack)
    -- body
    utils.requestServer( 'mall.buy', {{"mallId",CCString:create(self.storeId)},{"targetId",CCString:create(targetId)}, {"num",CCInteger:create(num)}},nil, function ( tbl ) 
         if callBack then
            -- body
            callBack(tbl)
         end 
    end ,nil)

end

function FactionKingdomStoreCtl:getBuyLimitLevel(limit_sciencelv)
    -- body
      
    if self.mallData then
        -- body 
        return  tonumber(self.mallData.scienceLv) >= tonumber(limit_sciencelv)
      
    end

     return false   
end



function FactionKingdomStoreCtl:getScienceLv(scienceId,scienceLv)
    -- body

      self.techCtl =  self.techCtl or require("game.NewWorld.tech.FactionKingdomTechController").getInstance()
      local data =  self.techCtl: findScienceConfigByIdAndLv(scienceId,scienceLv)
      
      if data then
        -- body
         return data.name 
      end
      local  key  = scienceId.."_"..scienceLv
      local seienceName = self.sciceneData[key]
      if seienceName then
        -- body
         return seienceName
      end

      local  sciecneXml =  luaXmlController:getGroupByKey("luaxml_clash_kingdom_science") or {}
      if next(sciecneXml) == nil then
        -- body
        return "671959"
      end
      for key,v in pairs(sciecneXml) do
        -- body
          if v.scienceId == tostring(scienceId) and v.scienceLv == tostring(scienceLv) then
            -- body
              self.sciceneData[v.scienceId .."_"..v.scienceLv] = v.name
              return v.name
          end
      end

      return "671959"
end
function FactionKingdomStoreCtl:getCurrenciesNums(itemId)
    -- body
    local m_itemId = tonumber(itemId)
    local toolInfo = ToolController:call("getToolInfoForLua", m_itemId)
    if toolInfo then
        

        return toolInfo:call("getCNT")
    end
    
    return 0
end



return FactionKingdomStoreCtl