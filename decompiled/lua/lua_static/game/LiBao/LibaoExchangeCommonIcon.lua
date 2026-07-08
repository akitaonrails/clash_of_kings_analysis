local LibaoExchangeCommonIcon = class("LibaoExchangeCommonIcon",
	function()
        return cc.Layer:create() 
	end
)
LibaoExchangeCommonIcon.__index = LibaoExchangeCommonIcon

function LibaoExchangeCommonIcon.create()
    -- local goldList = LiBaoController.getInstance():getCurLiBaoMapInLua(0)
    -- if #goldList == 0 then
    --     return false
    -- end

    local tabList = LiBaoController.getInstance():getTabShowTypeBySort()
    if tabList[1] then
        local goldList = tabList[1]
        local ret = LibaoExchangeCommonIcon.new(goldList, true)
        return ret
    else
        return false
    end
end

function LibaoExchangeCommonIcon.createByGiftList(list, showTime, endTime)
    if list then
        local ret = LibaoExchangeCommonIcon.new(list, showTime, endTime)
        return ret
    else
        return false
    end
end

-- showType 2 新月卡展示界面
function LibaoExchangeCommonIcon:ctor(goldList, showTime, endTime)
    local  proxy = cc.CCBProxy:create()

    local ccbiUrl = "ccbi/LiBaoCommonIconNew.ccbi"
    local  node  = CCBReaderLoad(ccbiUrl, proxy, self)
    if(nil == node) then
        return
    end
    self:addChild(node)
    self.nodeccb = node
    self.itemData = goldList[1]
    self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "lua/"
    self.posX = 0
    self.posY = 0

    self.m_ani1Layer:removeAllChildren(true)

    self.v_showTime = showTime
    self.m_endTime = endTime
    self.m_nodeTime:setVisible(self.v_showTime)

    self:initConfigData()
    registerNodeEventHandler(self)
    if self.m_cfg_table ~= nil then
        self.m_ani:setVisible(false)
        self:initCommonSkeleton()
        self:initCommonIcon()
        self:initParticale()
    else
        self.m_ani:setVisible(true)
    end

	return self
end

function LibaoExchangeCommonIcon:onEnter()
    if self.v_showTime then
        self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) 
            if not tolua.isnull(self) then
                self:update(dt) 
            end
        end, 1, false)
        self:update()
    end
end
function LibaoExchangeCommonIcon:onExit()
    if self.v_showTime then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
end

function LibaoExchangeCommonIcon:initConfigData()
    local popImg = self.itemData.popup_image
    local cfg_file = self.rootPath .. "/resources/"..popImg..".lua"--"LiBao_sh_test.lua"--

    if cc.FileUtils:getInstance():isFileExist(cfg_file) then
        local cfg_lua_path = "resources/"..popImg..".lua"
        package.loaded[cfg_lua_path] = nil
        require(cfg_lua_path)
        self.m_cfg_table = cfg_table
    else
        self.m_cfg_table = nil
    end

    -- 新增特殊处理，根据礼包
    local iconConfig_cfg = LiBaoController.getInstance():getLiBaoIconConfig()
    local iconConfig = nil
    -- dump(iconConfig, "iconConfig is: ")
    if table_is_empty(iconConfig_cfg) then
    -- 数据表无效，暂时写死
        iconConfig = {
            ["LiBao_kongditu_texiao"] = {x="-5", y="-2"},
            ["LiBao_kings_reinforce_z2"] = {x="0", y="20"},
        }
    else
        iconConfig = clone(iconConfig_cfg)
    end

    local iconInfo = nil
    if iconConfig[popImg] then
        iconInfo = iconConfig[popImg]
    else
        local pos = string.find(popImg, "_%u%u")
        if pos == nil then
            pos = string.find(popImg, "_default")
        end
        if pos then
            local newstr = string.sub(popImg, 1, pos - 1)
            iconInfo = iconConfig[newstr]
        end
    end

    if iconInfo then
        local x = tonumber(iconInfo.x) or 0
        local y = tonumber(iconInfo.y) or 0
        local lbX, lbY = self.m_ani1Layer:getPosition()
        self.m_ani1Layer:setPosition(cc.p(lbX + x, lbY + y))
        self.posX = x
        self.posY = y
    end
end

function LibaoExchangeCommonIcon:update(dt)
    local curTime = getWorldTime()
    local lastTime = ""
    if self.m_endTime then
        curTime = getTimeStamp()
        lastTime = self.m_endTime - curTime
    elseif self.itemData.time > 0 then
        local gapTime = self.itemData["end"] - curTime
        local count = math.floor(gapTime/(self.itemData.time*3600))
        lastTime = self.itemData["end"] - self.itemData.time*3600*count - curTime
    else
        lastTime = self.itemData["end"] - curTime
    end
    if lastTime < 0 then
        lastTime = 0
    end
    self.m_timeLabel:setString(format_time(lastTime))
end

function LibaoExchangeCommonIcon:initCommonIcon()
    local popImg = self.itemData.popup_image

    if self.m_cfg_table ~= nil 
        and self.m_cfg_table["iconOrder"]
        then
        local ani1Size = self.m_ani1Layer:getContentSize()
        baseNode = cc.Node:create()
        self.m_ani1Layer:addChild(baseNode, tonumber(self.m_cfg_table["iconOrder"]))
        baseNode:setPositionX(ani1Size.width*0.5)
        baseNode:setAnchorPoint(cc.p(0.5, 0))

        local newPath = popImg .."_new_icon"
        local plistFile = self.rootPath.."/LiBaoIcon/"..newPath..".plist"

        if cc.FileUtils:getInstance():isFileExist(plistFile) then
            loadLuaResource(plistFile)
            local dic1 = CCDictionary:create()
            dic1:setObject(CCString:create(tostring(newPath..".png")), "1")
            local sprN = CCLoadSprite:comFunc("createSprite", dic1)
            baseNode:addChild(sprN)
            sprN:setAnchorPoint(cc.p(0.5, 0))
        end
    end
end


function LibaoExchangeCommonIcon:initCommonSkeleton()
    local dic1 = CCDictionary:create()
    if nil==self.m_ani1Layer then
        return
    end

    if (isAndroid()) then
        targetPlatform = "android/"
    else
        targetPlatform = "ios/"
    end

    local layerScale = 1
    local layerX = 0
    local layerY = 0
    local altas = ""
    local json = ""
    local aniName = "animation"
    local popImg = self.itemData.popup_image
    altas = self.rootPath .. "/skeleton/"..targetPlatform .."sk_"..popImg.."_icon.atlas"
    json = self.rootPath .. "/skeleton/"..targetPlatform .."sk_"..popImg.."_icon.json"
    aniName = "animation"

    if not cc.FileUtils:getInstance():isFileExist(json)
        or not cc.FileUtils:getInstance():isFileExist(altas) 
        then
        return
    end
    -------------------------------------可配置icon位置-------------------------------------
    if self.m_cfg_table ~= nil then
        if self.m_cfg_table["layerX"]~=nil then
            layerX=tonumber(self.m_cfg_table["layerX"])
        end
        if self.m_cfg_table["layerY"]~=nil then
            layerY=tonumber(self.m_cfg_table["layerY"])
        end
        if self.m_cfg_table["layerScale"]~=nil then
            layerScale=tonumber(self.m_cfg_table["layerScale"])
        end
    end
    -------------------------------------可配置icon位置-------------------------------------s
    if self.m_cfg_table ~= nil and not self.m_cfg_table["spineOrder"] and self.m_cfg_table["spineHide"] then
        dump(" why not come in")
        return
    end

    local ani1Size = self.m_ani1Layer:getContentSize()
    local baseNode = self.m_ani1Layer
    if self.m_cfg_table ~= nil 
        and self.m_cfg_table["spineOrder"]
        then
        baseNode = cc.Node:create()
        self.m_ani1Layer:addChild(baseNode, tonumber(self.m_cfg_table["spineOrder"]))
        baseNode:setPositionX(ani1Size.width*0.5)
        baseNode:setAnchorPoint(cc.p(0.5, 0))
    else
        self.m_ani1Layer:setScale(layerScale)
        self.m_ani1Layer:setPosition(cc.p(layerX + self.posX,layerY + self.posY))
    end


    local fileUtils = cc.FileUtils:getInstance()
    local filedata = fileUtils:isFileExist(json) and fileUtils:getFileSize(json)
    -- fileUtils 没有把getFileData 暴露给lua 帮用文件大小做为文件md5 的替代
    local file_md5 = filedata
    local same_md5 = file_md5 and file_md5 == 37708
    self.m_default_icon = same_md5

    local animationObj = same_md5 and utils.isSpineResReady("libao_icon1_face") and 
     utils.createSpine( "libao_icon1_face", "animation" ) or IFSkeletonAnimation:call("create", json, altas)
    if animationObj then
        baseNode:addChild(animationObj)
        animationObj:setAnimation(0, aniName, true)

        self.m_animationObj = animationObj
    end
end

function LibaoExchangeCommonIcon:initParticale()
    local popImg = self.itemData.popup_image
    if self.m_cfg_table then
        -- dump(cfg_table, "cfg_table is: ~~~~~~")
        if self.m_cfg_table["particleList"] ~= nil then
            -- 粒子列表，即多个粒子效果组
            local list = self.m_cfg_table["particleList"]
            local baseNode = cc.Node:create()
            self.m_ani1Layer:addChild(baseNode, tonumber(self.m_cfg_table["particleOrder"]))
            local size = self.m_ani1Layer:getContentSize()
            -- baseNode:setAnchorPoint(cc.p(0.5, 0))
       
            baseNode:setPosition(cc.p(size.width * 0.5, 0))
            for index, par in pairs(list) do
                local base = cc.Node:create()
                baseNode:addChild(base)
                local parPos = par.parPos or 0
                local parPosX = par.parPosX or 0
                local parPosY = par.parPosY or 0
                local parScale = par.parScale or 1
                base:setPosition(cc.p(parPosX, size.height*parPos*0.5 + parPosY))

                for _, value in pairs(par.parName) do
                    local path = tostring(self.rootPath.."/particles/"..tostring(value))
                    local particle1 = ParticleController:call("createParticleForLua", path)
                    if nil ~= particle1 then
                        base:addChild(particle1)
                    end
                end
            end
        elseif self.m_cfg_table["particle"]~=nil then
            local parPosX = 0
            local parPosY = 0
            local parScale = 0
            if self.m_cfg_table["particle"]["parPosX"]~=nil then
                parPosX=tonumber(self.m_cfg_table["particle"]["parPosX"])
            end
            if self.m_cfg_table["particle"]["parPosY"]~=nil then
                parPosY=tonumber(self.m_cfg_table["particle"]["parPosY"])
            end
            if self.m_cfg_table["particle"]["parScale"]~=nil then
                parScale=tonumber(self.m_cfg_table["particle"]["parScale"])
            end

            if self.m_cfg_table["particle"]["parName"]~=nil then
                if self.m_cfg_table["particleOrder"] then
                    local baseNode = cc.Node:create()
                    self.m_ani1Layer:addChild(baseNode, tonumber(self.m_cfg_table["particleOrder"]))
                    local size = self.m_ani1Layer:getContentSize()
                    baseNode:setAnchorPoint(cc.p(0.5, 0))
                    if self.m_cfg_table["parPos"] == nil then
                        self.m_cfg_table["parPos"] = 1
                    end
               
                    baseNode:setPosition(cc.p(size.width * 0.5, size.height*self.m_cfg_table["parPos"]*0.5))
                    for key,value in pairs(self.m_cfg_table["particle"]["parName"]) do  
                        local path = tostring(self.rootPath.."/particles/"..tostring(value))
                        local particle1 = ParticleController:call("createParticleForLua", path)
                        if nil ~= particle1 then
                            baseNode:addChild(particle1)
                        end 
                    end 
                else
                    for key,value in pairs(self.m_cfg_table["particle"]["parName"]) do  
                        -- print("self.m_cfg_table[particle][parName]======>value:"..tostring(value)) 
                        local path = tostring(self.rootPath.."/particles/"..tostring(value))
                        local particle1 = ParticleController:call("createParticleForLua", path)
                        if nil ~= particle1 then
                            particle1:setScale(tonumber(parScale))
                            self.m_ani1Layer:addChild(particle1, 2)
                            particle1:setPosition(CCPoint(tonumber(parPosX),tonumber(parPosY)))
                        end 
                    end 
                end
            end
        end
    end
end

return LibaoExchangeCommonIcon