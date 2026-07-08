--[[
Description: 游戏内一些场景界面内的截图分享
    sceneKey: 前端表game_scene_share中的id
    a.使用方法:
        1.判断当前配置Id是否打开截图分享： checkCanShareByKey(scebeKey)
        2.节点上添加截屏按钮:addShareButtonOnNode(pNode, params)
        3.调用截屏方法recordSceneWithKey(sceneKey) --ps.如果你是通过方法2创建的按钮，不需要调这个接口，按钮里实现了
    参考:GodGiftOtherNode:checkCanShare()
    b.模版扩展:
        1.参考当前三个模版，看下getTempleteNodeByType() 和 combineTempleteNode()，确保能调用到就OK
Author: HanXiaoQiang
Date: 2020-09-07 15:11:13
LastEditTime: 2020-09-11 09:55:21
LastEditors: HanXiaoQiang
--]]
local GameSceneShareController = class("GameSceneShareController")
local __instance = nil

local templetNodeName = "_gameSceneShareTNode" --模版节点Name，用于绘制后删除

function GameSceneShareController.getInstance()
    if __instance == nil then
        __instance = GameSceneShareController.new()
    end
    return __instance
end

function GameSceneShareController:purgeData()
    __instance = nil
end

--构造,初始化一些配置表数据
function GameSceneShareController:ctor()
    self._sceneShareData = {} --场景分享配置数据
    self._mainFunctionOn = nil --缓存开关
    self:initData()
end

--初始化配置数据
function GameSceneShareController:initData()
    local xmLData = CCCommonUtilsForLua:getGroupByKey("game_scene_share")
    for k,v in pairs(xmLData) do
        self._sceneShareData[k] = {
            id = v.id, 
            show = atoi(v.show) == 1, 
            templeteType = atoi(v.add_model), -- 0,不加 1-3对应3个模版选择
            combineMode = atoi(v.combine_mode),--拼接位置
            descDialog = v.text,
            tag = v.tag or v.id
        }
    end
end

--提供C++调用
function GameSceneShareController:fireEvent(key, dict)
    if key == nil or dict == nil then
        return
    end
    local tbl = dictToLuaTable(dict)
    local sceneKey = tbl.sceneKey
    --检查是否开启
    if key == "checkCanShareByKey" then
        local show = self:checkCanShareByKey(sceneKey) and "1" or "0"
        dict:setObject(CCString:create(show), "show")
        return
    --调用截屏
    elseif key == "recordSceneWithKey" then
        self:recordSceneWithKey(sceneKey)
        return
    --检查并创建截屏分享按钮
    elseif key == "checkAndCreateShareBtn" then
        local show = self:checkCanShareByKey(sceneKey)
        if not show then
            return
        end
        local pNode = dict:objectForKey("pNode") --添加到指定父节点
        if not pNode then            
            return
        end
        --创建按钮的参数
        local params = {
            spriteName = tbl.spriteName,
            buttonSize = cc.size(atoi(tbl._width),atoi(tbl._height)),
            position = ccp(atoi(tbl._posX),atoi(tbl._posY)),
            sceneKey=sceneKey
        }
        self:addShareButtonOnNode(pNode,params)
    end
end

--判断能否分享
function GameSceneShareController:checkCanShareByKey(sceneKey)
    --功能开关
    if self._mainFunctionOn == nil then
        self._mainFunctionOn = CCCommonUtilsForLua:isFunOpenByKey("game_scene_share")
    end
    if not self._mainFunctionOn then
        return false
    end
    --配表开关
    if not self._sceneShareData[sceneKey] then
        return false
    end
    return self._sceneShareData[sceneKey].show
end

--保存图片并打开分享界面
function GameSceneShareController:recordSceneWithKey(sceneKey)
    local props = self._sceneShareData[sceneKey] or {}
    if not next(props) then
        return
    end
    --记录打点
    local scene = CCDirector:sharedDirector():getRunningScene()
    scene:removeChildByName(templetNodeName)
    -- 原生界面打开或进程进入onpause后，就不做操作
    if cc.Texture2D:getIsOnPause() == false then
        local templeteNode = self:getTempleteNodeByType(props.templeteType,sceneKey)
        if templeteNode then
            self:combineTempleteNode(scene, templeteNode, props.combineMode)
        end
        local winSize = CCDirector:sharedDirector():getIFWinSize()
        local offsetHeight = 0
        --底部向下拼接扩展尺寸
        if templeteNode and props.combineMode == 3 then
            offsetHeight = templeteNode:getContentSize().height
        end
        local texture = cc.RenderTexture:create(winSize.width, winSize.height+offsetHeight,2,21)
        texture:beginWithClear(0, 0, 0, 1.0)        
        scene:visit()
        texture:endToLua()

        -- 截图文件名加入时间戳，防止同名图片修改后Glide缓存不更新的问题
        local fileName = string.format("gameSceneSharePNG_%s_record_%d.png", sceneKey, os.time())
        local fileUtils = CCFileUtils:sharedFileUtils()
        local tempDir = string.format("tempShare/%s/", sceneKey)
        local fullDir = fileUtils:getWritablePath() .. tempDir
        fileUtils:removeDirectory(fullDir)  -- 无法知道上一份截图名字，直接删除sceneKey文件夹
        fileUtils:createDirectory(fullDir)  -- 每个sceneKey对应一个独立的文件夹，方便删除
        local picPath = fullDir .. fileName
        --有纹理缓存，清除
        local oldTexture  = cc.Director:getInstance():getTextureCache():getTextureForKey(picPath)
        if(nil ~= oldTexture) then
            cc.Director:getInstance():getTextureCache():removeTextureForKey(picPath)
        end
        local function savePic( )
            -- 新增相对路径
            texture:saveToFile(tempDir .. fileName, false)
        end

        local function openShareView()  
            local shareTag = "CommonShareView_"..props.tag            
            local view = Drequire("game.CommonPopup.CommonShareView"):create(3, "", picPath, nil,shareTag)
            if view and view:hasAnyShareChannel() then
                PopupViewController:addPopupView(view)
            end
        end
        local function removeShareNode()
            scene:removeChildByName(templetNodeName)
        end
        local saveFun = cc.CallFunc:create(savePic)
        local openViewFun = cc.CallFunc:create(openShareView)
        local removeNode = cc.CallFunc:create(removeShareNode)
        local delay = cc.DelayTime:create(0.2)
        local seq = cc.Sequence:create(saveFun,delay,openViewFun,removeNode)
        scene:runAction(seq)
    end
end

--返回表配置数据
function GameSceneShareController:getScenePropsByKey(sceneKey)
    return self._sceneShareData[sceneKey]
end

--获取要拼接的模版type和设置位置
--如果扩展的模版文件名称遵循1，2，3...这里不需要维护了
function GameSceneShareController:getTempleteNodeByType(templete_type,sceneKey)
    if templete_type == nil or templete_type == 0 then
        return
    end
    CCLoadSprite:call("loadDynamicResourceByName", "Common_share_face")
    local filePath = table.concat({"game.gameShare.shareTemplete.","GameSceneShareType",templete_type,"Node"})
    local node = Drequire(filePath).new(sceneKey)
    --根据配置的模版位置,来定位
    return node
end

--如果又添加了新的组合拼接方式，这里需要扩展
--@desc:组合节点 pNode-父节点 templeteNode-模版节点 combineMode-组合类型
function GameSceneShareController:combineTempleteNode(pNode, templeteNode, combineMode)
    if pNode == nil or templeteNode == nil then
        return
    end
    local nodeSize = templeteNode:getContentSize()
    local combineFun = {
        [0] = function()
            --不组合
        end,
        
        [1] = function()
            --视窗底部
            pNode:addChild(templeteNode)
            templeteNode:setName(templetNodeName)
            templeteNode:setPosition(ccp(0,0))
        end,
        [2] = function()
            --视窗上部
            pNode:addChild(templeteNode)
            templeteNode:setName(templetNodeName)
            local winSize = CCDirector:sharedDirector():getIFWinSize()
            templeteNode:setPosition(ccp(0,winSize.height - nodeSize.height))            
        end,
        [3] = function()
            --向上拼接
            pNode:addChild(templeteNode)
            templeteNode:setName(templetNodeName)
            local winSize = CCDirector:sharedDirector():getIFWinSize()
            templeteNode:setPosition(ccp(0,winSize.height))            
        end
    }
    if combineFun[combineMode] then
        combineFun[combineMode]()
    end
end

--获取领主头像
function GameSceneShareController:getPlayerHeadPicNode()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local info_pic      = playerInfo:getProperty("pic")
	local info_picVer   = playerInfo:getProperty("picVer")
	local info_uid      = playerInfo:getProperty("uid")
    local info_picfraId = playerInfo:getProperty("picfraId")
    local info_level    = playerInfo:getProperty("level")
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 95)
    --领主等级
    local levelNode = cc.Node:create()
    headIcon:addChild(levelNode)
    levelNode:setPosition(ccp(-33,-33))
    local levelBG = CCLoadSprite:createSprite("level.png")
    levelNode:addChild(levelBG)
    local levelTxt = cc.Label:createWithSystemFont(info_level, "Helvetica", 18, cc.size(0.0,0))
    levelNode:addChild(levelTxt)
    return headIcon
end

--获取领主半身像
function GameSceneShareController:getPlayerMiddlePicNode()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local pic = playerInfo:getProperty("pic")
    return CCCommonUtilsForLua:makeRolePortrait(pic)
end

--@desc:创建截屏分享按钮
--@params:spriteName(按钮贴图),buttonSize（按钮尺寸）,position（按钮位置）,sceneKey（id）
function GameSceneShareController:addShareButtonOnNode(pNode, params)
    if not pNode then
        return
    end
    pNode:removeChildByName("gameSceneShareBtn")
    local btn = Drequire("game.gameShare.GameSceneShareBtn").new(params)
    if btn then
        btn:setName("gameSceneShareBtn")
        pNode:addChild(btn)
        return
    end
end

return GameSceneShareController

