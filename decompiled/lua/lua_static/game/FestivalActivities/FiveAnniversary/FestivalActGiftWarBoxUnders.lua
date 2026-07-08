--注释
--para2 格式 para2 = “650337|giftWar_lihe.png”  底图块的图片和名字
local FestivalActGiftWarBoxUnders = class("FestivalActGiftWarBoxUnders", function (  )
    return cc.Layer:create()
end)

function FestivalActGiftWarBoxUnders:ctor(cityInfo,actId)   
   
    local node = cc.Node:create()
    self:addChild(node)
     local para2 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", actId, "para2")
   -- local para2 = "|gift_under.png|30,80"
    --local para2 = "|sk_giftBoxTile.atlas;giftBoxTile.json;animation|0,0"

    local underData =  string.split( para2,"|")   
    local pic = ""
    local aniData = string.split(underData[2],";")
    local isPic = true
    if aniData and #aniData > 2 then
        local dpath = CCFileUtils:sharedFileUtils():getWritablePath() .. 'dresource/'
        local json = dpath .. aniData[2]
        local atlas = dpath .. aniData[1]

        
        if  cc.FileUtils:getInstance():isFileExist(json) == true and cc.FileUtils:getInstance():isFileExist(atlas) == true then
            local animationObj = IFSkeletonAnimation:call('create', json, atlas)
            if animationObj then
                animationObj:setAnimation(0, animation, true)
                node:addChild(animationObj)
                isPic = false
                local adjustData = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", actId, "para3")--57541 -- "gift_under.png|-30,-20|1.4"
                if adjustData and #adjustData > 0 then
                    local adjustInfo = string.split(adjustData,",")
                    local scale = adjustInfo[1] and tonumber(adjustInfo[1]) or 1
                    local adjustX = adjustInfo[3] and tonumber(adjustInfo[3]) or 0
                    local adjustY = adjustInfo[5] and tonumber(adjustInfo[5]) or 0
                    if adjustInfo[2] == "0" then
                        adjustX = 0 - adjustX
                    end
                    if adjustInfo[4] == "0" then
                        adjustY = 0 - adjustY
                    end
                    animationObj:setPosition(adjustX, adjustY)
                    animationObj:setScale(scale)
                end
            end
        else

        end
    else
       pic = #underData > 1 and underData[2] or "giftWar_lihe.png"
    end
    if isPic then
         local sf = CCLoadSprite:call("getSF",pic)
        pic = sf and  pic or "1706.png"
        local spr = CCLoadSprite:createSprite(pic)
        node:addChild(spr) 
    end
    if underData[3] then
        local pos = string.split(underData[3],",")
        if #pos >1 then
            node:setPosition(pos[1],pos[2])   
        end
      
    end 
     --添加粒子
    local para5 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", actId, "para5")
   -- para5 = "yinghuaban1.plist,yinghuashuxx.plist|0,100;0,100"
    if para5 == "" then return end

    local effect = string.split(para5,"|")
    local particlesParams = {tblParticles = {},tblPositions = {},isCreateNewParNode  = true}
    if #effect > 1 then
        particlesParams.tblParticles = string.split(effect[1],",")
        local posStr = string.split(effect[2],";")
        for i,v in ipairs(posStr) do
            local pos = string.split(v,",")
           table.insert(particlesParams.tblPositions,cc.p(pos[1],pos[2]))
        end
    end
   
    node:addChild(createParticlesNode(particlesParams))
end

function addFestivalActGiftWarBoxUnders( index,actid ,luatype)
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    local titleType = luatype == nil and WorldCityType.giftWarBox or luatype   
    if cityInfo:getProperty("luaType") ~= titleType then 
        dump(cityInfo:getProperty("luaType"),"addFestivalActGiftWarBoxUnders is ")       
        return nil
    end
    local pos = cityInfo:call("GetPositionInMap")    
    local ret = CCArray:create()
    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", actid, "para2")
    --local para2 = "|gift_under.png|30,80"
   
    local underData =  string.split( para2,"|")    
    local under = FestivalActGiftWarBoxUnders.new(cityInfo,actid)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)  
    if underData[1] == "" then
        return ret
    end
     -- 添加文本
    local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    if labelBatch then
        local nameBgPic = "name_bg.png" 
        local nameBg = CCLoadSprite:call("createSprite", nameBgPic)
        nameBg:setPosition(cc.p(0, -50))
        nameBg:setScaleX(1.2)
        under:addChild(nameBg)
         
        local nameStr = #underData > 1 and getLang(underData[1])or  getLang("650337")
        local nameLabel = cc.Label:createWithSystemFont(nameStr, "Helvetica", 18, cc.size(0.0,0))
        nameLabel:setColor(cc.c3b(242, 237, 222))
        nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        labelBatch:addChild(nameLabel, index)
        nameLabel:setPosition(pos.x, pos.y - 50)
        ret:addObject(nameLabel)
    end 
    return ret
end

return FestivalActGiftWarBoxUnders