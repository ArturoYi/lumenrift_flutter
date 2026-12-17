import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

import 'gulp_camera.dart';
import 'gulp_game.dart';
import 'gulp_theme.dart';
import 'rules/city_metrics.dart';
import 'rules/city_plan.dart';
import 'rules/city_run.dart';

/// 城区单位到场景单位。800×1600 缩成大约 16×32，阴影和深度才稳。
const _worldScale = 0.02;

/// 「吞咽之城」的三维画面。
///
/// 几何是运行时搭出来的网格：草地、马路、洞和每件道具。
/// 规则仍在 [CityRun]。这里只按它的位置、半径和翻倒进度摆节点。
class GulpCityView extends StatefulWidget {
  /// [game] 提供洞和道具。视图不推动规则。
  const GulpCityView({super.key, required this.game});

  /// 这一局。
  final GulpGame game;

  @override
  State<GulpCityView> createState() => _GulpCityViewState();
}

class _GulpCityViewState extends State<GulpCityView> {
  Scene? _scene;
  GulpCity? _city;
  var _failed = false;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  @override
  void dispose() {
    _scene?.dispose();
    super.dispose();
  }

  Future<void> _boot() async {
    Scene? scene;
    try {
      await Scene.initializeStaticResources();
      if (!mounted) {
        return;
      }
      scene = Scene();
      final world = Node(name: 'city')..scale = vm.Vector3.all(_worldScale);
      scene.add(world);
      final city = GulpCity.build(world, widget.game.run);
      _light(scene);
      if (!mounted) {
        scene.dispose();
        return;
      }
      setState(() {
        _scene = scene;
        _city = city;
      });
    } catch (_) {
      scene?.dispose();
      if (mounted) {
        setState(() => _failed = true);
      }
    }
  }

  void _light(Scene scene) {
    final sun = vm.Vector3(0.35, 0.82, 0.45);
    scene.skybox = Skybox(
      GradientSkySource(
        zenithColor: vm.Vector3(0.22, 0.48, 0.92),
        horizonColor: vm.Vector3(0.75, 0.86, 0.98),
        groundColor: vm.Vector3(0.20, 0.32, 0.16),
        sunDirection: sun,
        sunColor: vm.Vector3(6, 5.4, 4.6),
        sunSharpness: 800,
      ),
    );
    scene.environmentIntensity = 1.1;
    scene.directionalLight = DirectionalLight(
      direction: -sun,
      intensity: 5,
      castsShadow: true,
      shadowMaxDistance: 120,
      shadowCascadeCount: 3,
      shadowMapResolution: 1024,
      shadowSoftness: 0.14,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scene = _scene;
    final city = _city;
    if (scene == null || city == null) {
      return ColoredBox(
        color: GulpTheme.canvas,
        child: _failed
            ? const Center(child: Text('三维画面未能启动', style: GulpTheme.body))
            : null,
      );
    }
    return SceneView(
      scene,
      cameraBuilder: (_) {
        final size = context.size ?? const Size(1, 1);
        final run = widget.game.run;
        final shot = GulpShot.frame(
          holeX: run.holeX,
          holeZ: run.holeZ,
          radius: run.radius,
          viewport: size,
        );
        city.sync(run);
        return PerspectiveCamera(
          fovRadiansY: GulpShot.fovRadiansY,
          position: vm.Vector3(shot.eyeX, shot.eyeY, shot.eyeZ) * _worldScale,
          target:
              vm.Vector3(shot.targetX, shot.targetY, shot.targetZ) *
              _worldScale,
          fovNear: 0.05,
          fovFar: 800,
        );
      },
      loadingBuilder: (_, _) => const ColoredBox(color: GulpTheme.canvas),
      errorBuilder: (_, _, _) => const ColoredBox(color: GulpTheme.canvas),
    );
  }
}

/// 吞下后飘起的加数。用和三维镜头相同的投影，不另画一套平面城市。
class GulpPopLayer extends StatelessWidget {
  /// [game] 的 [GulpGame.pops] 由外面的帧循环刷新。
  const GulpPopLayer({super.key, required this.game});

  /// 这一局。
  final GulpGame game;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          if (size.width <= 0 || size.height <= 0 || game.pops.isEmpty) {
            return const SizedBox.expand();
          }
          final run = game.run;
          final shot = GulpShot.frame(
            holeX: run.holeX,
            holeZ: run.holeZ,
            radius: run.radius,
            viewport: size,
          );
          return Stack(
            children: [
              for (final pop in game.pops)
                if (shot.project(pop.x, 12, pop.z, size) case final point?)
                  Positioned(
                    left: point.dx,
                    top: point.dy - 22 - pop.age / GulpPop.life * 42,
                    child: FractionalTranslation(
                      translation: const Offset(-0.5, -1),
                      child: Text(
                        pop.label,
                        style: GulpTheme.shout.copyWith(
                          color: GulpTheme.popup.withValues(
                            alpha: (1 - pop.age / GulpPop.life).clamp(0, 1),
                          ),
                          fontSize: 22,
                        ),
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

/// 一座用基础网格搭成的玩具城。
class GulpCity {
  GulpCity._(this._hole, this._actors, this._scenery);

  final Node _hole;
  final List<_Actor> _actors;
  final List<_Scenery> _scenery;

  /// 往 [world] 里摆草地、路、洞和 [run] 里的每件道具。
  ///
  /// [world] 自己带统一缩放，子节点仍用城区单位。
  static GulpCity build(Node world, CityRun run) {
    final mats = _Mats();
    final cube = CuboidGeometry(vm.Vector3.all(1));
    final ball = SphereGeometry(radius: 0.5, segments: 16, rings: 8);
    final tube = CylinderGeometry(
      bottomRadius: 0.5,
      topRadius: 0.5,
      height: 1,
      radialSegments: 14,
    );
    final cone = CylinderGeometry(
      bottomRadius: 0.5,
      topRadius: 0,
      height: 1,
      radialSegments: 12,
    );
    final disc = DiscGeometry(radius: 1, segments: 48);
    final roof = WedgeGeometry(vm.Vector3(1, 1, 1));
    final kit = _Kit(cube, ball, tube, cone, disc, roof, mats);
    _layGround(world, kit);
    final hole = _layHole(world, kit);
    final actors = <_Actor>[];
    for (final prop in run.props) {
      final node = Node(name: prop.id);
      final facing = Node();
      if (prop.role == PropRole.house) {
        final sign = prop.x < CityMetrics.startX ? 1.0 : -1.0;
        facing.rotation = vm.Quaternion.axisAngle(
          vm.Vector3(0, 1, 0),
          sign * math.pi / 2,
        );
      }
      node.add(facing);
      kit.prop(facing, prop);
      world.add(node);
      actors.add(_Actor(prop.id, node));
    }
    final scenery = <_Scenery>[];
    const trees = <(double, double)>[
      (180, 230),
      (630, 250),
      (150, 470),
      (690, 490),
      (210, 720),
      (640, 740),
      (160, 980),
      (660, 1000),
      (250, 1300),
      (590, 1340),
    ];
    for (final tree in trees) {
      final node = Node();
      kit.tree(node, 11, 28);
      node.position = vm.Vector3(tree.$1, 0, tree.$2);
      world.add(node);
      scenery.add(_Scenery(node, tree.$1, tree.$2, 16));
    }
    final city = GulpCity._(hole, actors, scenery);
    city.sync(run);
    return city;
  }

  /// 让洞、道具和树跟上这一拍的 [run]。
  void sync(CityRun run) {
    _hole.position = vm.Vector3(run.holeX, 0.85, run.holeZ);
    // 只放大地面上的半径。竖向不跟着长，裂痕才不会变成一堵墙。
    final radius = math.max(run.radius, 0.001);
    _hole.scale = vm.Vector3(radius, 1, radius);
    final props = {for (final prop in run.props) prop.id: prop};
    for (final actor in _actors) {
      final prop = props[actor.id];
      if (prop == null || prop.motion == PropMotion.gone) {
        actor.node.visible = false;
        continue;
      }
      actor.node.visible = true;
      final pose = prop.motion == PropMotion.tip
          ? prop.pose.clamp(0.0, 1.0)
          : 0.0;
      final drop = pose * pose;
      actor.node.position = vm.Vector3(
        prop.x + (run.holeX - prop.x) * drop,
        -drop * prop.height * 0.75,
        prop.z + (run.holeZ - prop.z) * drop,
      );
      actor.node.scale = vm.Vector3.all(1 - 0.72 * pose);
      final tilt = GulpTilt.of(
        fromX: prop.x,
        fromZ: prop.z,
        holeX: run.holeX,
        holeZ: run.holeZ,
        pose: pose,
        role: prop.role,
        motion: prop.motion,
        amp: prop.amp,
        phase: prop.phase,
      );
      actor.node.rotation = vm.Quaternion.axisAngle(
        vm.Vector3(tilt.axisX, tilt.axisY, tilt.axisZ),
        tilt.angle,
      );
    }
    for (final item in _scenery) {
      final dx = item.x - run.holeX;
      final dz = item.z - run.holeZ;
      final reach = run.radius + item.foot;
      item.node.visible = dx * dx + dz * dz > reach * reach;
    }
  }
}

class _Actor {
  _Actor(this.id, this.node);

  final String id;
  final Node node;
}

class _Scenery {
  _Scenery(this.node, this.x, this.z, this.foot);

  final Node node;
  final double x;
  final double z;
  final double foot;
}

class _Mats {
  _Mats()
    : grass = _paint(GulpTheme.grass, 0.9),
      grassDeep = _paint(GulpTheme.grassDeep, 0.9),
      sidewalk = _paint(GulpTheme.sidewalk, 0.75),
      road = _paint(GulpTheme.road, 0.7),
      lane = _paint(GulpTheme.lane, 0.45),
      asphalt = _paint(GulpTheme.asphalt, 0.85),
      crack = _paint(GulpTheme.crack, 0.9),
      taxi = _paint(GulpTheme.taxi, 0.42),
      taxiDark = _paint(GulpTheme.taxiDark, 0.4),
      truck = _paint(GulpTheme.truckBody, 0.48),
      wall = _paint(GulpTheme.houseWall, 0.72),
      roof = _paint(GulpTheme.houseRoof, 0.62),
      tower = _paint(GulpTheme.towerWall, 0.28),
      glass = _paint(GulpTheme.window, 0.16),
      tree = _paint(GulpTheme.tree, 0.8),
      treeDeep = _paint(GulpTheme.treeDeep, 0.8),
      cone = _paint(GulpTheme.cone, 0.55),
      ink = _paint(GulpTheme.ink, 0.7),
      pink = _paint(GulpTheme.carPink, 0.45),
      blue = _paint(GulpTheme.carBlue, 0.45),
      mint = _paint(GulpTheme.carMint, 0.45),
      hole = _flat(GulpTheme.hole),
      holeCore = _flat(GulpTheme.holeCore);

  final Material grass;
  final Material grassDeep;
  final Material sidewalk;
  final Material road;
  final Material lane;
  final Material asphalt;
  final Material crack;
  final Material taxi;
  final Material taxiDark;
  final Material truck;
  final Material wall;
  final Material roof;
  final Material tower;
  final Material glass;
  final Material tree;
  final Material treeDeep;
  final Material cone;
  final Material ink;
  final Material pink;
  final Material blue;
  final Material mint;
  final Material hole;
  final Material holeCore;

  Material car(String id) {
    return switch (id.codeUnitAt(id.length - 1) % 3) {
      0 => pink,
      1 => blue,
      _ => mint,
    };
  }
}

class _Kit {
  _Kit(
    this.cube,
    this.ball,
    this.tube,
    this.cone,
    this.disc,
    this.roof,
    this.mats,
  );

  final Geometry cube;
  final Geometry ball;
  final Geometry tube;
  final Geometry cone;
  final Geometry disc;
  final Geometry roof;
  final _Mats mats;
  final vm.Quaternion _axle = vm.Quaternion.axisAngle(
    vm.Vector3(0, 0, 1),
    math.pi / 2,
  );

  void prop(Node parent, CityProp prop) {
    switch (prop.role) {
      case PropRole.crumb:
        _coneProp(parent, prop);
      case PropRole.small:
        tree(parent, prop.foot, prop.height);
      case PropRole.car:
        _vehicle(parent, prop, color: mats.car(prop.id), long: false);
      case PropRole.taxi:
        _vehicle(parent, prop, color: mats.taxi, long: false, taxi: true);
      case PropRole.truck:
        _vehicle(parent, prop, color: mats.truck, long: true);
      case PropRole.house:
        _house(parent, prop);
      case PropRole.tower:
        _tower(parent, prop);
    }
  }

  void tree(Node parent, double foot, double height) {
    final trunk = height * 0.42;
    parent.add(
      _box(mats.ink, 0, trunk / 2, 0, foot * 0.28, trunk, foot * 0.28),
    );
    parent.add(_sphere(mats.treeDeep, 0, height * 0.55, 0, foot * 1.7));
    parent.add(
      _sphere(mats.tree, -foot * 0.35, height * 0.78, foot * 0.1, foot * 1.35),
    );
    parent.add(
      _sphere(mats.tree, foot * 0.4, height * 0.7, -foot * 0.15, foot * 1.1),
    );
  }

  void _coneProp(Node parent, CityProp prop) {
    final diameter = prop.foot * 1.5;
    parent.add(
      Node(mesh: Mesh(cone, mats.cone))
        ..position = vm.Vector3(0, prop.height / 2, 0)
        ..scale = vm.Vector3(diameter, prop.height, diameter),
    );
    parent.add(
      _box(
        mats.lane,
        0,
        prop.height * 0.58,
        0,
        diameter * 0.7,
        prop.height * 0.08,
        diameter * 0.7,
      ),
    );
  }

  void _vehicle(
    Node parent,
    CityProp prop, {
    required Material color,
    required bool long,
    bool taxi = false,
  }) {
    final length = prop.foot * (long ? 3.2 : 2.55);
    final width = prop.foot * 1.15;
    final height = prop.height;
    final wheelR = height * 0.18;
    final wheelW = width * 0.16;
    final bodyH = height * (long ? 0.46 : 0.4);
    final bodyY = wheelR * 0.85 + bodyH / 2;
    final axleZ = length * 0.32;
    final axleX = width * 0.42;
    for (final x in [-axleX, axleX]) {
      for (final z in [-axleZ, axleZ]) {
        parent.add(
          Node(mesh: Mesh(tube, mats.ink))
            ..position = vm.Vector3(x, wheelR, z)
            ..rotation = _axle
            ..scale = vm.Vector3(wheelR * 2, wheelW, wheelR * 2),
        );
      }
    }
    parent.add(_box(color, 0, bodyY, 0, width, bodyH, length));
    final cabinH = height * 0.28;
    final cabin = taxi ? mats.taxiDark : mats.glass;
    parent.add(
      _box(
        cabin,
        0,
        wheelR * 0.85 + bodyH + cabinH / 2,
        -length * 0.06,
        width * 0.72,
        cabinH,
        length * 0.42,
      ),
    );
    if (taxi) {
      parent.add(
        _box(mats.ink, 0, bodyY, 0, width * 1.02, bodyH * 0.12, length * 1.02),
      );
      parent.add(
        _box(
          mats.lane,
          0,
          wheelR * 0.85 + bodyH + cabinH + height * 0.08,
          -length * 0.02,
          width * 0.34,
          height * 0.12,
          width * 0.22,
        ),
      );
    }
  }

  void _house(Node parent, CityProp prop) {
    final width = prop.foot * 2.05;
    final height = prop.height;
    final wallH = height * 0.62;
    final depth = prop.foot * 1.7;
    parent.add(_box(mats.wall, 0, wallH / 2, 0, width, wallH, depth));
    parent.add(
      Node(mesh: Mesh(roof, mats.roof))
        ..position = vm.Vector3(0, wallH, 0)
        ..scale = vm.Vector3(width * 1.18, height * 0.42, depth * 1.12),
    );
    final winY = wallH * 0.62;
    final winZ = depth * 0.52;
    parent.add(
      _box(
        mats.glass,
        -width * 0.22,
        winY,
        winZ,
        width * 0.22,
        wallH * 0.22,
        0.6,
      ),
    );
    parent.add(
      _box(
        mats.glass,
        width * 0.22,
        winY,
        winZ,
        width * 0.22,
        wallH * 0.22,
        0.6,
      ),
    );
    parent.add(
      _box(mats.roof, 0, wallH * 0.22, winZ, width * 0.18, wallH * 0.42, 0.6),
    );
  }

  void _tower(Node parent, CityProp prop) {
    final width = prop.foot * 1.7;
    final height = prop.height;
    parent.add(_box(mats.tower, 0, height / 2, 0, width, height, width));
    const rows = 6;
    for (var row = 0; row < rows; row++) {
      final y = height * (0.16 + row * 0.13);
      final band = height * 0.04;
      final span = width * 0.7;
      final thick = width * 0.08;
      final face = width * 0.5;
      parent.add(_box(mats.glass, 0, y, face, span, band, thick));
      parent.add(_box(mats.glass, 0, y, -face, span, band, thick));
      parent.add(_box(mats.glass, face, y, 0, thick, band, span));
      parent.add(_box(mats.glass, -face, y, 0, thick, band, span));
    }
  }

  Node _box(
    Material material,
    double x,
    double y,
    double z,
    double width,
    double height,
    double depth,
  ) {
    return Node(mesh: Mesh(cube, material))
      ..position = vm.Vector3(x, y, z)
      ..scale = vm.Vector3(width, height, depth);
  }

  Node _sphere(
    Material material,
    double x,
    double y,
    double z,
    double diameter,
  ) {
    return Node(mesh: Mesh(ball, material))
      ..position = vm.Vector3(x, y, z)
      ..scale = vm.Vector3.all(diameter);
  }
}

void _layGround(Node world, _Kit kit) {
  const margin = 2000.0;
  final width = CityMetrics.width + margin * 2;
  final depth = CityMetrics.depth + margin * 2;
  world.add(
    Node(
        name: 'ground',
        mesh: Mesh(PlaneGeometry(width: width, depth: depth), kit.mats.grass),
      )
      ..position = vm.Vector3(CityMetrics.width / 2, 0, CityMetrics.depth / 2)
      ..shadowStatic = true,
  );
  const patches = <(double, double, double)>[
    (80, 180, 70),
    (700, 360, 90),
    (120, 860, 80),
    (680, 1200, 86),
  ];
  for (final patch in patches) {
    world.add(
      Node(mesh: Mesh(kit.disc, kit.mats.grassDeep))
        ..position = vm.Vector3(patch.$1, 0.35, patch.$2)
        ..scale = vm.Vector3(patch.$3, 1, patch.$3)
        ..shadowCastingMode = ShadowCastingMode.off,
    );
  }
  final avenueX = CityMetrics.startX;
  final midZ = CityMetrics.depth / 2;
  world.add(
    kit._box(
      kit.mats.sidewalk,
      avenueX,
      0.2,
      midZ,
      140,
      0.28,
      CityMetrics.depth,
    )..shadowStatic = true,
  );
  world.add(
    kit._box(kit.mats.road, avenueX, 0.42, midZ, 104, 0.28, CityMetrics.depth)
      ..shadowStatic = true,
  );
  for (final z in const [540.0, 820.0, 1100.0, 1380.0]) {
    world.add(
      kit._box(
        kit.mats.sidewalk,
        CityMetrics.width / 2,
        0.2,
        z,
        CityMetrics.width,
        0.28,
        72,
      )..shadowStatic = true,
    );
    world.add(
      kit._box(
        kit.mats.road,
        CityMetrics.width / 2,
        0.42,
        z,
        CityMetrics.width,
        0.28,
        48,
      )..shadowStatic = true,
    );
  }
  var dashZ = 24.0;
  while (dashZ < CityMetrics.depth - 16) {
    world.add(
      kit._box(kit.mats.lane, avenueX, 0.64, dashZ, 3.2, 0.12, 12)
        ..shadowCastingMode = ShadowCastingMode.off,
    );
    dashZ += 36;
  }
}

Node _layHole(Node world, _Kit kit) {
  final hole = Node(name: 'hole')..shadowCastingMode = ShadowCastingMode.off;
  hole.add(
    Node(mesh: Mesh(kit.disc, kit.mats.asphalt))..scale = vm.Vector3.all(1.28),
  );
  hole.add(
    Node(mesh: Mesh(kit.disc, kit.mats.hole))
      ..position = vm.Vector3(0, 0.04, 0),
  );
  hole.add(
    Node(mesh: Mesh(kit.disc, kit.mats.holeCore))
      ..position = vm.Vector3(0, 0.08, 0)
      ..scale = vm.Vector3(0.58, 1, 0.58),
  );
  const spikes = 16;
  for (var index = 0; index < spikes; index++) {
    final angle = index / spikes * math.pi * 2;
    final reach = index.isEven ? 1.18 : 1.02;
    final length = index.isEven ? 0.46 : 0.28;
    hole.add(
      Node(mesh: Mesh(kit.cube, kit.mats.crack))
        ..position = vm.Vector3(
          math.cos(angle) * reach,
          0.06,
          math.sin(angle) * reach,
        )
        ..rotation = vm.Quaternion.axisAngle(vm.Vector3(0, 1, 0), angle)
        ..scale = vm.Vector3(0.07, 0.12, length),
    );
  }
  world.add(hole);
  return hole;
}

Material _paint(Color color, double roughness) {
  return PhysicallyBasedMaterial()
    ..baseColorFactor = _linear(color)
    ..metallicFactor = 0
    ..roughnessFactor = roughness;
}

Material _flat(Color color) {
  return UnlitMaterial()
    ..baseColorFactor = _linear(color)
    ..displayReferred = true;
}

vm.Vector4 _linear(Color color) {
  double channel(double value) {
    if (value <= 0.04045) {
      return value / 12.92;
    }
    return math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  }

  return vm.Vector4(
    channel(color.r),
    channel(color.g),
    channel(color.b),
    color.a,
  );
}
