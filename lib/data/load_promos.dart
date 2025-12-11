import 'package:walletko/models/load_promo_model.dart';

final List<LoadPromo> allLoadPromos = [
  // Globe Promos
  LoadPromo(network: 'Globe', name: 'GoSHARE99', description: '15GB all-access data, shareable', price: 99.0),
  LoadPromo(network: 'Globe', name: 'Go50', description: '5GB all-access data for 3 days', price: 50.0),
  LoadPromo(network: 'Globe', name: 'GoUNLI350', description: 'Unli all-net calls & texts, 8GB data for 30 days', price: 350.0),

  // TM Promos
  LoadPromo(network: 'TM', name: 'EasySURF50', description: '2GB data, 1GB/day for FB, YT, etc.', price: 50.0),
  LoadPromo(network: 'TM', name: 'All-Net Surf 20', description: '2 days unli all-net calls & texts, 100MB data', price: 20.0),

  // GOMO Promos
  LoadPromo(network: 'GOMO', name: 'No Expiry 25GB', description: '25GB data with no expiry', price: 299.0),
  LoadPromo(network: 'GOMO', name: 'Unli Data 499', description: '30 days unlimited data (up to 5Mbps)', price: 499.0),

  // Smart Promos
  LoadPromo(network: 'Smart', name: 'Magic Data 99', description: '2GB non-expiring data', price: 99.0),
  LoadPromo(network: 'Smart', name: 'All Data 50', description: '2GB all-access data for 3 days', price: 50.0),
  LoadPromo(network: 'Smart', name: 'Giga Video 99', description: '2GB data + 1GB/day for video apps', price: 99.0),

  // TNT Promos
  LoadPromo(network: 'TNT', name: 'SurfSaya 20', description: '100MB data + 100MB/day for FB & Messenger', price: 20.0),
  LoadPromo(network: 'TNT', name: 'Unli 5G Data 299', description: '7 days unli 5G data', price: 299.0),

  // DITO Promos
  LoadPromo(network: 'DITO', name: 'Level-Up 99', description: '7GB data, unli all-net calls & texts for 30 days', price: 99.0),
  LoadPromo(network: 'DITO', name: 'Data Sachets 10', description: '1GB data for 1 day', price: 10.0),
];
