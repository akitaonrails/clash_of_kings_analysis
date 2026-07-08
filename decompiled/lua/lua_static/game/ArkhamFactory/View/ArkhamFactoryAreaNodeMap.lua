--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                           区域 地图                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local ArkhamFactoryAreaNodeMap = class("ArkhamFactoryAreaNodeMap", cc.Node)

local UnlockController = require("unlock_system.UnlockController")

--[[********************************************************************************************
* createView -- 创建区域地图                                                                    *
*                                                                                             *
*               地图分为2层                                                                     *
*               1. 显示区域之间连接线的层                                                         *
*               2. 区域节点图像层                                                                *
*                                                                                             *
* PARMA:                                                                                      *
*       areaArr : 激活的区域数据信息                                                             *
*                                                                                             *
*=============================================================================================]]
function ArkhamFactoryAreaNodeMap:createView(areaArr)
    self.areasIdMap = {}
    self.areaArr = areaArr
    self.areas = {}
    self.areaLines = {}
    self.lineLayer = cc.Node:create()
    self.nodeLayer = cc.Node:create()
    self:addChild(self.lineLayer)
    self:addChild(self.nodeLayer)

    self.config = ArkhamFactoryController:getAllAreaConfig()

    -- self.minX = 0
    -- self.maxX = 0
    -- self.minY = 0
    -- self.maxY = 0

    --先创建节点上的图像
    --在创建节点图像的时候，还要把整个地图的最大包围盒计算出来
    for _, v in pairs(self.config) do
        local node = Drequire("game.ArkhamFactory.View.ArkhamFactoryAreaNode").new()
        self.areas[v.id] = node
        node:initView(v)
        node:creatLightAnim(v.id)
        self.nodeLayer:addChild(node)
        node:setLock( not self:areaIsUnLock(v.id) )

        -- if node.minX < self.minX then 
        --     self.minX = node.minX
        -- end
        -- if node.maxX > self.maxX then 
        --     self.maxX = node.maxX
        -- end
        -- if node.minY < self.minY then 
        --     self.minY = node.minY
        -- end
        -- if node.maxY > self.maxY then 
        --     self.maxY = node.maxY
        -- end
    end

    -- self.minX = self.minX - ArkhamFactoryController:getAreaMapBorder()
    -- self.maxX = self.maxX + ArkhamFactoryController:getAreaMapBorder()
    -- self.minY = self.minY - ArkhamFactoryController:getAreaMapBorder()
    -- self.maxY = self.maxY + ArkhamFactoryController:getAreaMapBorder()

    --发现一个问题，配置表拿到所有数据后，第一步要先找根节点
    --根据配置生成多叉树，根据多叉树拿到根节点
    --数据结构如下，所有数据放到 hashmap 中，以id为key
    self.lineNodeTree = {}
    local lastNode = nil
    for _, v in pairs(self.config) do
        lastNode = self:createLineNodeTreeNode(v)
    end
    
    --lastNode就是最终的根节点，每次创建节点的时候都暂存一下
    --由于不知道config 配置在 循环的时候 节点的顺序，lastNode不一定是哪个节点
    --下面根据循环来不停的查找 父节点，具体次数 要看最终创建的节点所在的深度
    --比直接遍历 树的hashMap 要剩很多计算性能
    while lastNode.parent ~= nil do
        lastNode = lastNode.parent
        
    end

    --lineNodeTree 节点的结构如下
    --{
    -- id:xxxx
    -- pos : {x:0, y:0}
    -- child: [node, node ...] 如果没有子节点，就没有child 字段
    --}
    self.startX = 0
    self.startY = 0
    
    if lastNode ~= nil then 
        --根节点的坐标就是进入当前 区域地图 时默认看到的坐标
        self.startX = lastNode.pos.x
        self.startY = lastNode.pos.y
        local defaultNodes = {}
        table.insert(defaultNodes, lastNode)
        self:addPendingNodeQueue(defaultNodes)
        self:createWithPendingNodeQueueFirst()
    end

end

function ArkhamFactoryAreaNodeMap:getBoundSize()
    self.minX = nil
    self.maxX = nil
    self.minY = nil
    self.maxY = nil

    for _, v in pairs(self.config) do
        local unlock = ArkhamFactoryController:checkAreaIsUnLock(v.id)
        local node = self.areas[v.id]

        if unlock and self.minX==nil then 
            self.minX = node.minX
        end

        if unlock and self.maxX==nil then 
            self.maxX = node.maxX
        end

        if unlock and self.minY==nil then 
            self.minY = node.minY
        end

        if unlock and self.maxY==nil then 
            self.maxY = node.maxY
        end

        if unlock and node.minX < self.minX then 
            self.minX = node.minX
        end
        if unlock and node.maxX > self.maxX then 
            self.maxX = node.maxX
        end
        if unlock and node.minY < self.minY then 
            self.minY = node.minY
        end
        if unlock and node.maxY > self.maxY then 
            self.maxY = node.maxY
        end
    end

    self.minX = self.minX - ArkhamFactoryController:getAreaMapBorder()
    self.maxX = self.maxX + ArkhamFactoryController:getAreaMapBorder()
    self.minY = self.minY - ArkhamFactoryController:getAreaMapBorder()
    self.maxY = self.maxY + ArkhamFactoryController:getAreaMapBorder()

    return cc.size(self.maxX - self.minX, self.maxY - self.minY)
end

function ArkhamFactoryAreaNodeMap:reDraw()
    for _, v in pairs(self.areas) do
        v:reDraw()
    end
    for _, v in pairs(self.areaLines) do
        v:reDraw()
    end
end

--[[********************************************************************************************
* areaIsUnLock -- 判断区域是否解锁                                                               *
*                                                                                             *
* PARMA:                                                                                      *
*       areaId : 区域id                                                                        *
*                判断数据是根据网络 self.areaArr 查询的                                           *
*                                                                                             *
*=============================================================================================]]
function ArkhamFactoryAreaNodeMap:areaIsUnLock(areaId)
    if self.areaArr == nil then
        return false
    end
    local serverUnlocked = false
    for _ , v in pairs(self.areaArr) do
        if v.areaId == areaId then
            serverUnlocked = true
            break
        end
    end
    if not serverUnlocked then
        return false
    end
    -- 解锁系统条件判定 (luaxml_arkham_area.unlock_condition)
    local condStr = luaXmlController:getPropByIdGroup("luaxml_arkham_area",  tostring(areaId), "unlock_condition")
    if not condStr or condStr == "" then
        return true
    end
    local passed = UnlockController.getInstance():checkWithDetail({
        feature_key = "arkham_area_" .. tostring(areaId),
        scatter_spec_detail = condStr,
    })
    return passed == true
end

--[[********************************************************************************************
* areaUnLock -- 解锁区域                                                                       *
*                                                                                             *
* PARMA:                                                                                      *
*       areaId : 区域id                                                                        *
*                                                                                             *
*=============================================================================================]]
function ArkhamFactoryAreaNodeMap:areaUnLock(areaId)
    table.insert(self.areaArr, areaId)
    if self.areas[areaId] ~= nil then
        self.areas[areaId]:setLock(false)
        self.areas[areaId]:setLightVisible(areaId)
    end

    if self.areaLines[areaId] ~= nil then
        self.areaLines[areaId]:setLock(false)
    end
end

--[[********************************************************************************************
 * createLineNodeTreeNode -- 根据所有的区域配置文件生成多叉树 数据结构                                *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config : 所有的区域配置文件                                                              *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryAreaNodeMap:createLineNodeTreeNode(config)
    local data = {}
    if self.lineNodeTree[config.id] ~= nil then 
        data = self.lineNodeTree[config.id]
    else
        self.lineNodeTree[config.id] = data
    end
    data.id = config.id
    data.pos = self:getNodePosition(config)

    if config.next_id ~= nil then 
        local nextIds = string.split(config.next_id,";")
        if data.child == nil and #nextIds > 0 then 
            data.child = {}
        end
        for _, nextId in pairs(nextIds) do
            
            if self.lineNodeTree[nextId] ~= nil then 
                table.insert(data.child, self.lineNodeTree[nextId])
                self.lineNodeTree[nextId].parent = data
            else
                self.lineNodeTree[nextId] = {}
                table.insert(data.child, self.lineNodeTree[nextId])
                self.lineNodeTree[nextId].parent = data
            end
        end
    end
    return data
end

--[[********************************************************************************************
 * addPendingNodeQueue -- 向待处理节点队列中添加新的节点                                            *
 *                        这个队列是为了后续做 广度优先 遍历准备的 生成节点连线时使用                   *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       nodes : 新节点数组                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryAreaNodeMap:addPendingNodeQueue(nodes)
    ----dump(nodes, "添加的节点")
    if self.pendingNodeQueue == nil then 
        self.pendingNodeQueue = {}
    end

    for _, v in pairs(nodes) do
        if not self.areasIdMap[v.id] then
            table.insert(self.pendingNodeQueue, v)
            self.areasIdMap[v.id] = true
        end
    end
end

--[[********************************************************************************************
 * createWithPendingNodeQueueFirst -- 处理队列中的第一个节点, 生成该节点的连线                       *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryAreaNodeMap:createWithPendingNodeQueueFirst()
    if self.pendingNodeQueue == nil or #self.pendingNodeQueue <= 0 then 
        return
    end

    ----dump(self.pendingNodeQueue, "已有的节点")
    local node = self.pendingNodeQueue[1]
    table.remove(self.pendingNodeQueue, 1)
    ----dump(self.pendingNodeQueue, "删除后的 节点")
    self:createLineNode(node)
end

--[[********************************************************************************************
 * createLineNode -- 节点作为 父节点，计算 并 创建 当前节点的所有连线                                 *
 *                   该函数主要 用作 计算，创建在 createLineView 函数中                             *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       node : 要创建连线的节点                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryAreaNodeMap:createLineNode(node)
    --lineNodeTree node节点的结构如下
    --{
    -- id:xxxx
    -- pos : {x:0, y:0}
    -- child: [node, node ...] 如果没有子节点，就没有child 字段
    --}

    --先创建连接线
    --一个节点存在多个子节点，但最多只能支持 3个，这个遍历需要广度优先
    --三个节点的连接方式存在折线的情况，需要根据 收尾 节点的坐标关系判断 折线方向
    --规则如下：
    -- 如果节点 y 轴相同，x轴不同， 用 横线 ——
    -- 如果节点 x 轴相同，y轴不同， 用 竖线 ｜
    -- 如果节点 x 轴相同，y轴相同， 不绘制任何线
    -- 如果节点 x 轴不同，y轴不同，此时我们需要做如下规则处理
    -- 起点和终点形成举行，两点为对角线 端点
    -- 注意：连线是没有方向性 的，所有起点和终点的定义完全由他们的位置关系决定
    -- 起点位于左上角, 优先绘制 -|, 如果右侧 横线 被占用，切换到|-，如果 竖线｜被占用，变换成 斜线直连 参考图3
    -- 起点位于右上角, 优先绘制 |-, 如果左侧 横线 被占用，切换到-|，如果 竖线｜被占用，变换成 斜线直连 参考图4
    --
    -- A ----    ---- A   A --- C  C ---- A 
    --      |    |        | \            /| 
    --      |    |        |  \          / |
    --      B    B        D   B        B  D
    --
    -- 以上为子节点处理方式，原则在于 尽量保持一个节点的父节点位于节点的 上方
    -- 类似 图3 中 节点c 的情况，它的父节点位于左侧，其子节点的处理方式不变，但 左侧横线始终被占用

    if node.child == nil then
        self:createWithPendingNodeQueueFirst()
        return
    end

    --先找出来 横线 和 竖线 查找几何关系
    local geometricRelation = self:findHorizontalAndVerticalAndCoincide(node, node.child)
    node.hvcChild = geometricRelation.hvc
    
    --横竖都已计算数据，下面计算斜线的
    local diagonalChilds = self:calculateCornerType(node, geometricRelation.diagonal)
    node.diagonals = diagonalChilds

     -- --子节点都计算好了，生成图像
    self:createLineView(node)

    self:addPendingNodeQueue(node.child)
    self:createWithPendingNodeQueueFirst()
end

--[[********************************************************************************************
 * createLineView -- 创建 当前节点的所有连线 视图                                                  *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       lineNode : 要创建连线的节点                                                              *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryAreaNodeMap:createLineView(lineNode)
    for _, v in pairs(lineNode.hvcChild) do
        local line = Drequire("game.ArkhamFactory.View.ArkhamFactoryAreaNodeLine").new()
        line:createView(v, lineNode.id, v.nodeId)
        self.areaLines[v.nodeId] = line
        line:setLock( not self:areaIsUnLock(v.nodeId) )
        self.lineLayer:addChild(line)
    end
    for _, v in pairs(lineNode.diagonals) do
        local line = Drequire("game.ArkhamFactory.View.ArkhamFactoryAreaNodeLine").new()
        line:createView(v, lineNode.id, v.nodeId)
        self.areaLines[v.nodeId] = line
        line:setLock( not self:areaIsUnLock(v.nodeId) )
        self.lineLayer:addChild(line)
    end
end

--[[********************************************************************************************
 * getNodePosition -- 将一条区域配置中的 位置信息提取出来 Point 数据类型                              *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config : 一个区域的 单条 配置                                                            *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryAreaNodeMap:getNodePosition(config)
    local pos_scale = string.split(config.pos_scale,";")
    return cc.p( tonumber(pos_scale[1]), tonumber(pos_scale[2]) )
end

--[[********************************************************************************************
 * findHorizontalAndVerticalAndCoincide -- 计算出 和父节点 位置 重合 垂直 水平 关系的子节点           *
 *                                         并生成连线的数据                                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       parent : 父节点                                                                        *
 *       childs : 子节点 数组                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryAreaNodeMap:findHorizontalAndVerticalAndCoincide(parent, childs)
    local rel = {}
    local notComplianceRules = {}
    local parentPos = parent.pos
    --coincide 重合
    --horizontal 横 up bottom
    --vertical 纵 left right
    for _, v in pairs(childs) do
        local lineData = {}
        lineData.lineStart = cc.p(parentPos.x, parentPos.y)
        lineData.lineEnd = cc.p(v.pos.x, v.pos.y)
        lineData.nodeId = v.id
        if parentPos.x == v.pos.x and parentPos.y == v.pos.y then 
            lineData.dir = "coincide" --方向重合
            -- table.insert(rel, lineData) --不画线，所以数据被直接丢弃
        elseif parentPos.x == v.pos.x and parentPos.y ~= v.pos.y then 
            table.insert(rel, lineData)
            --纵向的
            if parentPos.y < v.pos.y then 
                lineData.parentToSelfDir = "up"
                lineData.dir = "up"
                v.bottom = lineData
                parent.up = lineData
            else
                lineData.parentToSelfDir = "bottom"
                lineData.dir = "bottom"
                v.up = lineData
                parent.bottom = lineData
            end
        elseif parentPos.x ~= v.pos.x and parentPos.y == v.pos.y then 
            table.insert(rel, lineData)
            if parentPos.x < v.pos.x then 
                lineData.parentToSelfDir = "right"
                lineData.dir = "right"
                v.left = lineData
                parent.right = lineData
            else
                lineData.parentToSelfDir = "left"
                lineData.dir = "left"
                v.right = lineData
                parent.left = lineData
            end
        else
            table.insert(notComplianceRules, v)
        end
    end
    
    local data = {}
    data.hvc = rel --重合，横向，纵向 的子节点
    data.diagonal = notComplianceRules --对角线的节点
    return data
end

--[[********************************************************************************************
 * calculateCornerType -- 计算出 和父节点 位置 为对角线 关系的子节点                                 *
 *                        并生成连线的数据                                                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       parent : 父节点                                                                        *
 *       diagonalChilds : 子节点 数组                                                            *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryAreaNodeMap:calculateCornerType(parent, diagonalChilds)
    --此时parent的横竖都已经存在数据了，针对对角类型做拐角方式的判断
    --拐角类型可能会因为方向问题，将起始点和终点坐标做对调
    --这对这种情况，lineStart, lineEnd 两个字段，作为绘图的依据
    local rel = {}
    for _, v in pairs(diagonalChilds) do
        local check = false
        local lineData = {}
        lineData.nodeId = v.id
        if not check and parent.pos.x < v.pos.x and parent.pos.y > v.pos.y then 
            -- \方向 起点是 父节点
            lineData.lineStart = cc.p(parent.pos.x, parent.pos.y)
            lineData.lineEnd = cc.p(v.pos.x, v.pos.y)
            -- if parent["right"] == nil and v.up == nil then 
            if parent["right"] == nil then 
                --子节点 up 方向也是空的才可以
                lineData.dir = "rightBottom"
                check = true
                parent.right = lineData
                v.up = lineData
            end

            -- if not check and parent["bottom"] == nil and v.left == nil then 
            if not check and parent["bottom"] == nil then 
                lineData.dir = "bottomRight"
                check = true
                parent.bottom = lineData
                v.left = lineData
            end
            
            if not check then 
                lineData.dir = "diagonal"
                check = true
            end
            table.insert(rel, lineData)
        end
        if not check and parent.pos.x > v.pos.x and parent.pos.y < v.pos.y then 
            -- \方向 起点是子节点
            lineData.lineStart = cc.p(v.pos.x, v.pos.y)
            lineData.lineEnd = cc.p(parent.pos.x, parent.pos.y)
            -- if v["right"] == nil and parent.up == nil then 
            if parent.up == nil then 
                lineData.dir = "rightBottom"
                check = true
                parent.up = lineData
                v.right = lineData
            end

            -- if not check and v["bottom"] == nil and parent.left == nil then 
            if not check and parent.left == nil then 
                lineData.dir = "bottomRight"
                check = true
                parent.left = lineData
                v.bottom = lineData
            end
            
            if not check then 
                lineData.dir = "diagonal"
                check = true
            end
            table.insert(rel, lineData)
        end

        if parent.pos.x > v.pos.x and parent.pos.y > v.pos.y then 
            -- /方向 起点是 父节点
            ----dump("/方向 起点是 父节点")
            lineData.lineStart = cc.p(parent.pos.x, parent.pos.y)
            lineData.lineEnd = cc.p(v.pos.x, v.pos.y)
            -- if not check and parent["left"] == nil and v.up == nil then 
            if not check and parent["left"] == nil then 
                lineData.dir = "leftBottom"
                check = true
                parent.left = lineData
                v.up = lineData
            end

            -- if not check and parent["bottom"] == nil and v.right == nil then 
            if not check and parent["bottom"] == nil then 
                lineData.dir = "bottomLeft"
                check = true
                parent.bottom = lineData
                v.right = lineData
            end
            
            if not check then 
                lineData.dir = "diagonal"
                check = true
            end
            table.insert(rel, lineData)
        end
        if parent.pos.x < v.pos.x and parent.pos.y < v.pos.y then 
            -- /方向 起点是子节点
            ----dump("/方向 起点是 子节点")
            lineData.lineStart = cc.p(v.pos.x, v.pos.y)
            lineData.lineEnd = cc.p(parent.pos.x, parent.pos.y)

            -- if not check and v["left"] == nil and parent.up == nil then 
            if not check and parent.up == nil then 
                lineData.dir = "leftBottom"
                check = true
                parent.up = lineData
                v.left = lineData
            end

            -- if not check and v["bottom"] == nil and parent.right == nil then 
            if not check and parent.right == nil then 
                lineData.dir = "bottomLeft"
                check = true
                parent.right = lineData
                v.bottom = lineData
            end
            
            if not check then 
                lineData.dir = "diagonal"
                check = true
            end
            table.insert(rel, lineData)
        end
    end
    return rel
end

return ArkhamFactoryAreaNodeMap