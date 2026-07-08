local NewDragonFunc = class("DragonSkillListCell_New")

local dragonSpineWidth = 600
function NewDragonFunc.getDragonTexture(baseId, actionName, width, pro)
    local resource_type = CCCommonUtilsForLua:call("getPropById", baseId, "resource_type")
    -- resource_type = "1"
    if resource_type == "1"  then
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local spineName = CCCommonUtilsForLua:call("getPropById", baseId, "spine_name")
        -- local spineName = "dragon_mufu"
        if spineName == "" then
            -- return nil
            spineName = "dragon_mufu"
        end
        actionName = "animation"

        if baseId=="109006" then
            spineName = "qinlin_shijie_1"
        end
        -- actionName = "daiji"
        local skin_file = rootPath..spineName..".atlas"
        local skin_json = rootPath..spineName..".json"
        if cc.FileUtils:getInstance():isFileExist(skin_json) 
            and cc.FileUtils:getInstance():isFileExist(skin_file)
            then
            local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
            if animationObj then
                animationObj:setAnimation(0, actionName, true)
                animationObj:setScale(width/dragonSpineWidth)
                animationObj:setContentSize(cc.size(99999, 99999))
                animationObj.resource_type = 1
            end

            return animationObj
        end
    else
        MyPrint("modelName = ",modelName)
        local modelScale = tonumber(CCCommonUtilsForLua:call("getPropById", baseId, "modelScale")) or 1
        local packageName = CCCommonUtilsForLua:call("getPropById", baseId, "package_name")
        local textureName = CCCommonUtilsForLua:call("getPropById", baseId, "texture")
        local modelName = CCCommonUtilsForLua:call("getPropById", baseId, "model")
        local dragon3dModel = nil
        local rotationAngle = cc.vec3(-10,210,0)
          -- if IFDDNodeBase:call("IsDownOk", "scroll_bk") --[[and dragonInfo:call("getExploreState") ~= DragonExploreState.Resting]] then
        if IFDDNodeBase:call("IsDownOk", "scroll_bk") and pro >= 0.3 then
            rotationAngle = cc.vec3(-10, 120, 0)
        end          
      
        if modelName == "" then
            modelName = "neichenglong"
            textureName  = "neichenglong"
            dragon3dModel = IF3DModelForUI:call("create", modelName, textureName, actionName, width )
        elseif modelName == "bailong_red" then
           rotationAngle = cc.vec3(-10,180,0)
            modelScale = width/600 
            actionName = "daiji"
            dragon3dModel = IF3DModelForUI:call("create", modelName, textureName, actionName, 100,768 * 2,1024 * 2 )
        elseif modelName == "dragonShulong" then
            rotationAngle = cc.vec3(-10,140,0)
              actionName = "daiji"
              dragon3dModel = IF3DModelForUI:call("create", modelName, textureName, actionName, 170,768 * 2,1024 * 2 )
        elseif modelName == "shuilong_red" then
            rotationAngle = cc.vec3(-10,-145,0)
            actionName = "daiji"
            modelScale = width/800 
            actionName = "daiji"
            dragon3dModel = IF3DModelForUI:call("create", modelName, textureName, actionName, 70,768 * 2,1024 * 2 )
        elseif modelName == "qilin_red" then
            modelScale = width/400 * 0.8
            actionName = "daiji"
            rotationAngle = cc.vec3(-20, -135, 0)
            dragon3dModel = IF3DModelForUI:call("create", modelName, textureName, actionName, 100,768 * 2,1024 * 2 )
        elseif modelName == "huoniao" or modelName == "dragonShadow" then
            if DynamicResourceController2:call("checkDynamicResource", packageName) then
                dragon3dModel = IF3DModelForUI:call("create", modelName, textureName, actionName, width )
            else
                return
            end
        else
            dragon3dModel = IF3DModelForUI:call("create", modelName, textureName, actionName, width )
        end
        
        MyPrint("packageName,",packageName,"modelName =",modelName,"textureName =",textureName)
        if dragon3dModel == nil then
            return
        end      
        -- if textureName == "kirin" then 
        --     dragon3dModel = IF3DModelForUI:call("create", modelName, "kirin", actionName, width)
        -- end
        dragon3dModel:call("setTexture", DragonController:call("getDragon3DTexture", packageName, textureName))
      
      
        dragon3dModel:call("GetModel"):call("setRotation3D", rotationAngle)
        dragon3dModel:call("GetModel"):call("autoTabDefaultAction", true)
        -- dragon3dModel:setPosition(cc.p(self.ui.m_dragon:getContentSize().width / 2, 0))
        dragon3dModel:setScale(modelScale)
        MyPrint("NewDragonFunc.getDragonTexture dragon3dModel  ")
        return dragon3dModel
    end
end

return NewDragonFunc







