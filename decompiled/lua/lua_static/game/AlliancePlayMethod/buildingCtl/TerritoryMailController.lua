--年夜饭控制类
local TerritoryMailController = class('TerritoryMailController')
local instance = nil
-- 164038=砂岩
-- 164039=金剛石
-- 164040=大理石
-- 164041=花崗岩

-- SAND_STONE   = 12-- 砂岩 12
-- ,DIAMOND_STONE = 13 -- 金刚石 13
-- ,MARBLE = 14--大理石 14
-- ,GRANITE = 15-- 花岗岩 15

local priceData  = {
    ["1"] = {name = "105003",pic = "Commond7_icon_1.png",scale = 0.6}, 
    ["2"] = {name = "115810",pic = "Contribution_icon.png",scale = 0.6}, 
    ["12"] = {name = "164038",pic = "ui_sandstone.png",scale = 0.6}, 
    ["13"] = {name = "164039",pic = "ui_carbite.png",scale = 0.6}, 
    ["14"] = {name = "164040",pic = "ui_marble.png",scale = 0.6}, 
    ["15"] = {name = "164041",pic = "ui_granite.png",scale = 0.6},
    ["18"] = {name = "672245",pic = "newAStore_icon_chuanqi_94.png",scale = 0.4},  
    ["19"] = {name = "672246",pic = "newAStore_icon_wuzhuang94.png",scale = 0.4},            
    ["20"] = {name = "672247",pic = "newAStore_icon_kongyudianshu.png",scale = 0.4},            
    ["21"] = {name = "672248",pic = "newAStore_icon_chuancheng02.png",scale = 0.4},              
    ["22"] = {name = "672249",pic = "newAStore_icon_xinnian_94.png",scale = 0.4},     
    ["23"] = {name = "672250",pic = "newAStore_icon_yunlv02_94.png",scale = 0.4},                 
    ["24"] = {name = "672251",pic = "newAStore_icon_zhihuidianshu.png",scale = 0.4},     
}

function TerritoryMailController:getInstance()
    if not instance then
        instance = TerritoryMailController.new()
    end
    return instance
end

function TerritoryMailController:purge()
    instance = nil
end

function TerritoryMailController:ctor()

end



function TerritoryMailController:fireEventRef(newKey,dict)
    if newKey == "getMailContent" then
        local content = dict:valueForKey("content"):getCString()
        local afterContent = self:getMailContent(content)
        dict:setObject(CCString:create(afterContent), "afterContent")
    end 
end

function TerritoryMailController:getMailContent(content)

    if not string.isNilOrEmpty(content) then
		local strTbl = string.split(content,'|')

        local lang = strTbl[1]
        local territoryName = strTbl[2]
        local buildType =   strTbl[3]
        local  buildLv =  strTbl[4]


     
        local territoryPoint = strTbl[6]
         
        local buildname = ""
        if buildType == tostring( WorldCityType.TERRITORY_RESOURECE_BUILD ) then 
    
            local level = tonumber(buildLv)
            if level == 2 then 
                buildname = getLang("672220")
            elseif level == 3 then 
                buildname = getLang("672221")
            else 
                buildname = getLang("672219")
            end 

            
        elseif buildType == tostring( WorldCityType.TERRITORY_RESOURECE_STONE ) then 
            buildname =getLang("672243") 
        elseif buildType == tostring( WorldCityType.TERRITORY_NEVERLAND_RANCH ) then 
            buildname =getLang("52660662") 
        end 

        -- ["12"] = {name = "164038",pic = "ui_sandstone.png",scale = 0.6}, 
        -- ["13"] = {name = "164039",pic = "ui_carbite.png",scale = 0.6}, 
        -- ["14"] = {name = "164040",pic = "ui_marble.png",scale = 0.6}, 
        -- ["15"] = {name = "164041",pic = "ui_granite.png",scale = 0.6},
        -- ["18"] = {name = "672245",pic = "newAStore_icon_chuanqi_94.png",scale = 0.4},  
        -- ["19"] = {name = "672246",pic = "newAStore_icon_wuzhuang94.png",scale = 0.4},            
        -- ["20"] = {name = "672247",pic = "newAStore_icon_kongyudianshu.png",scale = 0.4},            
        -- ["21"] = {name = "672248",pic = "newAStore_icon_chuancheng02.png",scale = 0.4},              
        -- ["22"] = {name = "672249",pic = "newAStore_icon_xinnian_94.png",scale = 0.4},     
        -- ["23"] = {name = "672250",pic = "newAStore_icon_yunlv02_94.png",scale = 0.4},                 
        -- ["24"] = {name = "672251",pic = "newAStore_icon_zhihuidianshu.png",scale = 0.4},     
          
        local resData = {}
        if  strTbl[5] == "" then
           
            return   getLang("672332",territoryName,buildname)
        else 
            resData = string.split(strTbl[5],':')
        end 
      
        local resDescribe  = ""
        for  _,v in ipairs(resData) do 

            local  _data = string.split(v,",")
             
            local resName =  getLang(priceData[_data[1]].name)
          
            resDescribe = resDescribe..resName..":".._data[2].."\n"
        end 

        return  getLang(lang,territoryName,buildname,resDescribe,territoryPoint)

    end 

    return ""
end 


return TerritoryMailController